package com.fluxer

import android.annotation.SuppressLint
import android.app.ActivityManager
import android.app.AppOpsManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.os.Process
import android.provider.Settings
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

private data class MeshBackgroundSyncState(
    val optedIn: Boolean,
    val backgroundAllowed: Boolean,
    val batteryExempt: Boolean,
    val running: Boolean,
) {
    fun toMap(): Map<String, Any> =
        mapOf(
            "optedIn" to optedIn,
            "backgroundAllowed" to backgroundAllowed,
            "batteryExempt" to batteryExempt,
            "running" to running,
        )
}

class MeshBackgroundSyncBridge(private val context: Context) {
    fun register(flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_NAME,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                METHOD_GET_STATE -> {
                    val userId = call.argument<String>("userId")?.trim().orEmpty()
                    result.success(stateFor(userId).toMap())
                }
                METHOD_SYNC_FOR_USER -> {
                    val userId = call.argument<String>("userId")?.trim().orEmpty()
                    if (userId.isEmpty()) {
                        MeshBackgroundSyncService.disable(context)
                        result.success(disabledState().toMap())
                        return@setMethodCallHandler
                    }
                    MeshBackgroundSyncService.syncForUser(context, userId)
                    result.success(stateFor(userId).toMap())
                }
                METHOD_STOP -> {
                    MeshBackgroundSyncService.disable(context)
                    result.success(null)
                }
                METHOD_OPEN_BACKGROUND_SETTINGS ->
                    result.success(openAppSettings())
                METHOD_REQUEST_BATTERY_EXEMPTION ->
                    result.success(requestBatteryExemption())
                else -> result.notImplemented()
            }
        }
    }

    private fun stateFor(userId: String): MeshBackgroundSyncState {
        val active =
            userId.isNotEmpty() &&
                MeshBackgroundSyncStore.isActiveFor(context, userId)
        return MeshBackgroundSyncState(
            optedIn = active,
            backgroundAllowed = isBackgroundAllowed(),
            batteryExempt = isBatteryExempt(),
            running = active && MeshBackgroundSyncService.isRunning,
        )
    }

    private fun disabledState(): MeshBackgroundSyncState =
        MeshBackgroundSyncState(
            optedIn = false,
            backgroundAllowed = isBackgroundAllowed(),
            batteryExempt = isBatteryExempt(),
            running = false,
        )

    private fun isBackgroundAllowed(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            val activityManager =
                context.getSystemService(ActivityManager::class.java)
            if (activityManager?.isBackgroundRestricted == true) {
                return false
            }
        }
        return isRunInBackgroundAllowed()
    }

    private fun isRunInBackgroundAllowed(): Boolean {
        val appOps = context.getSystemService(AppOpsManager::class.java) ?: return true
        val ops =
            listOf(
                "android:run_in_background",
                "android:run_any_in_background",
            )
        return ops.all { op ->
            val mode =
                runCatching { appOpsMode(appOps, op) }.getOrNull()
                    ?: return@all true
            mode != AppOpsManager.MODE_IGNORED
        }
    }

    @Suppress("DEPRECATION")
    private fun appOpsMode(appOps: AppOpsManager, op: String): Int =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(op, Process.myUid(), context.packageName)
        } else {
            appOps.checkOpNoThrow(op, Process.myUid(), context.packageName)
        }

    private fun isBatteryExempt(): Boolean {
        val power = context.getSystemService(PowerManager::class.java) ?: return false
        return power.isIgnoringBatteryOptimizations(context.packageName)
    }

    private fun openAppSettings(): Boolean {
        val appContext = context.applicationContext ?: context
        val direct =
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", appContext.packageName, null),
            )
        val fallback = Intent(Settings.ACTION_APPLICATION_SETTINGS)
        return listOf(direct, fallback).any { intent ->
            runCatching {
                appContext.startActivity(
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                )
            }.isSuccess
        }
    }

    @SuppressLint("BatteryLife")
    private fun requestBatteryExemption(): Boolean {
        if (!isBackgroundAllowed()) {
            return openAppSettings()
        }
        if (isBatteryExempt()) {
            return true
        }
        val appContext = context.applicationContext ?: context
        val direct =
            Intent(
                Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                Uri.fromParts("package", appContext.packageName, null),
            )
        val fallback = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
        return listOf(direct, fallback).any { intent ->
            runCatching {
                appContext.startActivity(
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                )
            }.isSuccess
        }
    }

    companion object {
        const val CHANNEL_NAME = "fluxer_app/mesh_background_sync"
        private const val METHOD_GET_STATE = "getState"
        private const val METHOD_SYNC_FOR_USER = "syncForUser"
        private const val METHOD_STOP = "stop"
        private const val METHOD_OPEN_BACKGROUND_SETTINGS = "openBackgroundSettings"
        private const val METHOD_REQUEST_BATTERY_EXEMPTION = "requestBatteryExemption"
    }
}
