package com.aeidolon.vaultexplorer.pdf

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.ServiceConnection
import android.os.Build
import android.os.DeadObjectException
import android.os.IBinder
import android.os.RemoteException
import com.aeidolon.vaultexplorer.VeLog
import java.io.IOException
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executor
import java.util.concurrent.ScheduledThreadPoolExecutor
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean

/**
 * One bound connection to one [IsolatedPdfRendererService] instance, i.e. one isolated process, i.e. one
 * document. Owns the three things that keep a hostile PDF from taking the host down with it:
 *
 *  - an [IBinder.DeathRecipient]: if PDFium crashes (SIGSEGV on a crafted file) the host gets a callback and
 *    every later call fails with [RendererTerminatedException] instead of blocking or crashing the app;
 *  - a per-call watchdog: a PDF that sends PDFium into an endless loop cannot block a host thread forever,
 *    the process is killed after the timeout;
 *  - a single teardown path ([terminate]) that unlinks the death recipient and unbinds, so the process dies
 *    as soon as the document is closed.
 *
 * Must not be used from the main thread: [connect] and [call] block.
 */
internal class IsolatedPdfRendererClient(
    private val appContext: Context,
    private val instanceName: String,
    private val onUnexpectedDeath: () -> Unit,
) {
    private companion object {
        const val TAG = "IsolatedPdfRendererClient"

        /** Runs the connection callbacks inline on the thread the system delivers them on. */
        val DIRECT = Executor { it.run() }

        val WATCHDOG = ScheduledThreadPoolExecutor(1) { r ->
            Thread(r, "ve-pdf-watchdog").apply { isDaemon = true }
        }.apply { removeOnCancelPolicy = true }
    }

    private val connected = CountDownLatch(1)
    private val bound = AtomicBoolean(false)
    private val finished = AtomicBoolean(false)

    @Volatile private var service: IIsolatedPdfRenderer? = null
    @Volatile private var remote: IBinder? = null
    @Volatile private var reason = RendererTerminatedException.Reason.CLOSED

    val isTerminated: Boolean get() = finished.get()

    fun terminatedException() = RendererTerminatedException(reason)

    private val deathRecipient = IBinder.DeathRecipient { onDeath() }

    private val connection = object : ServiceConnection {
        override fun onServiceConnected(name: ComponentName?, binder: IBinder?) {
            if (binder == null) return onDeath()
            try {
                binder.linkToDeath(deathRecipient, 0)
            } catch (e: RemoteException) {
                // The process was already gone by the time we could watch it.
                return onDeath()
            }
            remote = binder
            service = IIsolatedPdfRenderer.Stub.asInterface(binder)
            connected.countDown()
        }

        // The framework would happily restart the service in a fresh process under BIND_AUTO_CREATE. We never
        // want that: the new process would know nothing about our document. Treat any loss as final.
        override fun onServiceDisconnected(name: ComponentName?) = onDeath()
        override fun onBindingDied(name: ComponentName?) = onDeath()
        override fun onNullBinding(name: ComponentName?) = onDeath()
    }

    /** Binds (BIND_AUTO_CREATE) and waits until the isolated process is up and watched. */
    fun connect(timeoutMs: Long) {
        val intent = Intent(appContext, IsolatedPdfRendererService::class.java)
        bound.set(true)
        val accepted = try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                // A distinct instance name gives each document its own isolated process.
                appContext.bindIsolatedService(
                    intent, Context.BIND_AUTO_CREATE, instanceName, DIRECT, connection,
                )
            } else {
                // API 26-28: one shared instance; PdfRendererRegistry admits one document at a time.
                appContext.bindService(intent, connection, Context.BIND_AUTO_CREATE)
            }
        } catch (e: SecurityException) {
            false
        }
        if (!accepted) {
            unbind()
            finished.set(true)
            throw IOException("could not bind the isolated PDF renderer")
        }
        if (!connected.await(timeoutMs, TimeUnit.MILLISECONDS)) {
            reason = RendererTerminatedException.Reason.TIMED_OUT
            terminate()
            throw terminatedException()
        }
        if (service == null) throw terminatedException()
    }

    /**
     * Runs [op] against the remote with a watchdog. Marshalable exceptions thrown by the service
     * (IllegalStateException, SecurityException...) pass through untouched.
     */
    fun <T> call(timeoutMs: Long, op: (IIsolatedPdfRenderer) -> T): T {
        val svc = service
        if (svc == null || finished.get()) throw terminatedException()

        val timedOut = AtomicBoolean(false)
        val watchdog = WATCHDOG.schedule(Runnable {
            timedOut.set(true)
            reason = RendererTerminatedException.Reason.TIMED_OUT
            // Killing the process is what unblocks the Binder call below (it fails with DeadObjectException).
            terminate()
        }, timeoutMs, TimeUnit.MILLISECONDS)
        try {
            return op(svc)
        } catch (e: DeadObjectException) {
            throw died(timedOut.get())
        } catch (e: RemoteException) {
            if (finished.get()) throw died(timedOut.get())
            throw IOException("isolated PDF renderer call failed: ${e.javaClass.simpleName}")
        } finally {
            watchdog.cancel(false)
        }
    }

    /** Polite shutdown (closeDocument), bounded by [timeoutMs], followed by the unconditional [terminate]. */
    fun closePolitely(timeoutMs: Long) {
        if (!finished.get()) {
            try {
                call(timeoutMs) { it.closeDocument() }
            } catch (e: Exception) {
                // Terminating next either way; the only thing worth knowing is that the polite path failed.
                VeLog.d(TAG) { "closeDocument failed: ${e.javaClass.simpleName}" }
            }
        }
        terminate()
    }

    /** Unlinks the death recipient and unbinds; the service's onDestroy then kills the isolated process. */
    fun terminate() {
        if (!finished.compareAndSet(false, true)) return
        unbind()
        connected.countDown()
    }

    private fun died(timedOut: Boolean): RendererTerminatedException {
        if (!timedOut) onDeath()
        return terminatedException()
    }

    private fun onDeath() {
        if (!finished.compareAndSet(false, true)) return
        reason = RendererTerminatedException.Reason.CRASHED
        unbind()
        connected.countDown()
        onUnexpectedDeath()
    }

    private fun unbind() {
        remote?.let {
            try {
                it.unlinkToDeath(deathRecipient, 0)
            } catch (e: NoSuchElementException) {
                // Already unlinked (the binder died first).
            }
        }
        if (bound.compareAndSet(true, false)) {
            try {
                appContext.unbindService(connection)
            } catch (e: IllegalArgumentException) {
                // Not registered any more (the bind itself failed); nothing left to release.
            }
        }
    }
}