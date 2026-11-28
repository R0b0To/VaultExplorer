package com.aeidolon.vaultexplorer.service

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import androidx.annotation.StringRes
import com.aeidolon.vaultexplorer.MainActivity
import com.aeidolon.vaultexplorer.R
import com.aeidolon.vaultexplorer.handlers.DisguiseModeHandlers
import com.aeidolon.vaultexplorer.util.NotificationLocale

/** Notification plumbing shared by the foreground services in this package. */
internal object ServiceNotifications {
    /** The app's name for titles and channel names -- the decoy's name while Mask Mode's decoy identity is active. */
    fun identityLabel(context: Context): String =
        NotificationLocale.wrap(context).getString(
            if (DisguiseModeHandlers.isDecoyActive(context)) R.string.decoy_app_name else R.string.app_name,
        )

    /**
     * Creates the low-importance, badge-less channel [channelId], named after the current identity.
     * [configure] adds any per-service channel settings.
     */
    fun ensureLowImportanceChannel(
        context: Context,
        channelId: String,
        @StringRes descriptionRes: Int,
        configure: NotificationChannel.() -> Unit = {},
    ) {
        val channel = NotificationChannel(channelId, identityLabel(context), NotificationManager.IMPORTANCE_LOW).apply {
            description = NotificationLocale.wrap(context).getString(descriptionRes)
            setShowBadge(false)
            configure()
        }
        context.getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }

    /** A tap target that brings the app to the front. */
    fun openAppIntent(context: Context): PendingIntent = PendingIntent.getActivity(
        context,
        0,
        Intent(context, MainActivity::class.java).setFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )
}
