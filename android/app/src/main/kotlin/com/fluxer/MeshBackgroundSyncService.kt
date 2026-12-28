package com.fluxer

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat

private const val NOTIFICATION_CHANNEL_ID = "fluxer_mesh_background_sync"
private const val NOTIFICATION_CHANNEL_NAME = "Mesh background sync"
private const val NOTIFICATION_ID = 0x75706d
private const val NOTIFICATION_TITLE = "Seeding mesh in background"
private const val NOTIFICATION_TEXT = "Fluxer is sharing mesh data with your devices"

class MeshBackgroundSyncService : Service() {
    companion object {
        @Volatile
        var isRunning: Boolean = false
            private set

        @Volatile
        private var runtimeRequested = false

        fun start(context: Context): Boolean {
            if (MainEngineState.activityStarted) {
                return false
            }
            val appContext = context.applicationContext ?: context
            val intent = Intent(appContext, MeshBackgroundSyncService::class.java)
            return runCatching {
                ContextCompat.startForegroundService(appContext, intent)
            }.isSuccess
        }

        fun stop(context: Context) {
            val appContext = context.applicationContext ?: context
            isRunning = false
            appContext.stopService(
                Intent(appContext, MeshBackgroundSyncService::class.java),
            )
            appContext
                .getSystemService(NotificationManager::class.java)
                ?.cancel(NOTIFICATION_ID)
        }

        fun syncForUser(context: Context, userId: String) {
            if (userId.isBlank()) {
                disable(context)
                return
            }
            MeshBackgroundSyncStore.setActiveFor(context, userId)
            runtimeRequested = true
            if (MainEngineState.activityStarted) {
                stop(context)
            } else {
                start(context)
            }
        }

        fun disable(context: Context) {
            runtimeRequested = false
            MeshBackgroundSyncStore.clear(context)
            stop(context)
        }

        fun onAppForeground(context: Context) {
            if (isRunning) {
                stop(context)
            }
        }

        fun onAppBackground(context: Context) {
            if (runtimeRequested) {
                start(context)
            }
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (
            MeshBackgroundSyncStore.activeUserId(this) == null ||
                MainEngineState.activityStarted
        ) {
            stopSelf(startId)
            return START_NOT_STICKY
        }
        val started = runCatching {
            ServiceCompat.startForeground(
                this,
                NOTIFICATION_ID,
                buildNotification(),
                foregroundServiceType(),
            )
        }.isSuccess
        if (!started) {
            isRunning = false
            stopSelf(startId)
            return START_NOT_STICKY
        }
        isRunning = true
        return START_STICKY
    }

    override fun onTimeout(startId: Int, fgsType: Int) {
        stopSelf()
    }

    override fun onDestroy() {
        isRunning = false
        ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
        super.onDestroy()
    }

    private fun foregroundServiceType(): Int =
        when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE ->
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q ->
                ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
            else -> 0
        }

    private fun buildNotification(): Notification {
        val manager = getSystemService(NotificationManager::class.java)
        if (
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                manager?.getNotificationChannel(NOTIFICATION_CHANNEL_ID) == null
        ) {
            manager?.createNotificationChannel(
                NotificationChannel(
                    NOTIFICATION_CHANNEL_ID,
                    NOTIFICATION_CHANNEL_NAME,
                    NotificationManager.IMPORTANCE_LOW,
                ).apply {
                    setShowBadge(false)
                },
            )
        }
        val launchIntent =
            Intent(this, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
        val contentIntent =
            PendingIntent.getActivity(
                this,
                0,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        return NotificationCompat.Builder(this, NOTIFICATION_CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_fluxer)
            .setContentTitle(NOTIFICATION_TITLE)
            .setContentText(NOTIFICATION_TEXT)
            .setContentIntent(contentIntent)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setShowWhen(false)
            .setOnlyAlertOnce(true)
            .setSilent(true)
            .setLocalOnly(true)
            .setOngoing(true)
            .build()
    }
}
