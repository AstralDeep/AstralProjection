package com.astraldeep.projection.notifications

import android.Manifest
import android.app.NotificationManager
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat

/**
 * Adapter for interfacing with the Android Notification System.
 * Aligned with Spec 105: Content-free wake and local posting.
 */
class NotificationAdapter(private val context: Context) {

    private val notificationManager =
        context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    /**
     * Checks if the app has permission to post notifications.
     * Handles Android 13 (API 33) requirement.
     */
    fun hasPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
        } else {
            true // Permissions granted at install time on older OS
        }
    }

    /**
     * Displays a local notification after a mesh sync has occurred.
     * Content is sourced locally from the AstralKernel, not the push payload.
     */
    fun showLocalNotification(id: Int, title: String, content: String) {
        if (!hasPermission()) {
            // Log denial for audit boundaries
            return
        }

        val builder = NotificationCompat.Builder(context, NotificationChannelManager.CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_dialog_info) // Placeholder for AppIcon
            .setContentTitle(title)
            .setContentText(content)
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)
            .setAutoCancel(true)

        notificationManager.notify(id, builder.build())
    }

    /**
     * Handles unsupported device behavior or provider failures.
     */
    fun handleProviderFailure(errorCode: String) {
        // Implementation for graceful degradation
        // In a thin-client mesh, this might trigger a fallback to long-polling if authorized
    }

    fun dismissNotification(id: Int) {
        notificationManager.cancel(id)
    }
}
