package com.aeidolon.vaultexplorer.automation

import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationManagerCompat
import com.aeidolon.vaultexplorer.handlers.ScheduledSyncHandlers
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import com.aeidolon.vaultexplorer.VeLog

/** Starts directly from the user's exact alarm so Android permits its foreground notification. */
class ScheduledVaultSyncService : Service() {
    companion object {
        private const val TAG = "ScheduledVaultSyncService"
    }

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private var activeRuns = 0

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val data = intent?.let { ScheduledSyncHandlers.inputFromServiceIntent(this, it) }
        val vaultUri = data?.getString(ScheduledVaultSyncWorker.KEY_VAULT_URI)
        if (data == null || vaultUri.isNullOrBlank() ||
            !ScheduledSyncHandlers.isScheduleActive(this, data) ||
            !NotificationManagerCompat.from(this).areNotificationsEnabled()
        ) {
            stopSelfResult(startId)
            return START_NOT_STICKY
        }

        try {
            val notification = ScheduledSyncNotification.create(this)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(
                    ScheduledSyncNotification.NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC,
                )
            } else {
                startForeground(ScheduledSyncNotification.NOTIFICATION_ID, notification)
            }
        } catch (e: Exception) {
            VeLog.diagE(TAG, e) { "Could not start scheduled sync foreground service" }
            stopSelfResult(startId)
            return START_NOT_STICKY
        }

        activeRuns++
        ScheduledSyncHandlers.cancelLegacyWorkForInput(this, data)
        runCatching { ScheduledSyncHandlers.scheduleNextOccurrence(this, data) }
            .onFailure { VeLog.diagE(TAG, it) { "Could not schedule the next daily run" } }

        scope.launch {
            try {
                if (!ScheduledVaultSyncRunner(applicationContext, data).run()) {
                    VeLog.diagE(TAG) { "Scheduled sync failed for rule ${data.getString(ScheduledVaultSyncWorker.KEY_RULE_ID)}" }
                }
            } catch (e: CancellationException) {
                throw e
            } catch (e: Exception) {
                VeLog.diagE(TAG, e) { "Scheduled sync crashed" }
            } finally {
                withContext(Dispatchers.Main) {
                    activeRuns = (activeRuns - 1).coerceAtLeast(0)
                    if (activeRuns == 0) {
                        stopForeground(STOP_FOREGROUND_REMOVE)
                        stopSelfResult(startId)
                    }
                }
            }
        }
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        scope.cancel()
        super.onDestroy()
    }
}
