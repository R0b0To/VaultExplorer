package com.aeidolon.vaultexplorer.automation

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.aeidolon.vaultexplorer.AppExecutors
import com.aeidolon.vaultexplorer.handlers.ScheduledSyncHandlers
import com.aeidolon.vaultexplorer.VeLog

/** Restores daily alarms after boot, app replacement, timezone changes, or access grant. */
class ScheduledVaultSyncRescheduleReceiver : BroadcastReceiver() {
    companion object {
        private val executor = AppExecutors.singleThread("ve-sync-reschedule")
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action !in setOf(
                Intent.ACTION_BOOT_COMPLETED,
                Intent.ACTION_MY_PACKAGE_REPLACED,
                Intent.ACTION_TIME_CHANGED,
                Intent.ACTION_TIMEZONE_CHANGED,
                ScheduledSyncHandlers.ACTION_EXACT_ALARM_PERMISSION_CHANGED,
            )
        ) return

        val pending = goAsync()
        executor.execute {
            try {
                ScheduledSyncHandlers.rescheduleAll(context)
            } catch (e: Exception) {
                VeLog.diagE("ScheduledVaultSync", e) { "Could not restore scheduled sync alarms" }
            } finally {
                pending.finish()
            }
        }
    }
}
