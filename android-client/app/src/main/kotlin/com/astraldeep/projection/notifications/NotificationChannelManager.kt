package com.astraldeep.projection.notifications

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.os.Build

/**
 * Manages Notification Channels for Android O and above.
 */
object NotificationChannelManager {
    const val CHANNEL_ID = "astral_mesh_sync"
    private const val CHANNEL_NAME = "Astral Mesh Updates"
    private const val CHANNEL_DESCRIPTION = "Notifications for mesh synchronization and updates"

    fun createNotificationChannel(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val importance = NotificationManager.IMPORTANCE_DEFAULT
            val channel = NotificationChannel(CHANNEL_ID, CHANNEL_NAME, importance).apply {
                description = CHANNEL_DESCRIPTION
            }
            val notificationManager =
                context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.createNotificationChannel(channel)
        }
    }
}
