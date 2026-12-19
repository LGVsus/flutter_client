package com.fluxer

import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

private data class MeshBackgroundSyncState(
    val optedIn: Boolean,
    val batteryExempt: Boolean,
    val running: Boolean,
) {
    fun toMap(): Map<String, Any> =
        mapOf(
            "optedIn" to optedIn,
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
                        MeshBackgroundSyncService.stop(context)
                        result.success(disabledState().toMap())
                        return@setMethodCallHandler
                    }
                    MeshBackgroundSyncService.syncForUser(context, userId)
                    result.success(stateFor(userId).toMap())
                }
                METHOD_SET_ENABLED -> {
                    val userId = call.argument<String>("userId")?.trim().orEmpty()
                    val enabled = call.argument<Boolean>("enabled") == true
                    if (userId.isEmpty()) {
                        result.success(disabledState().toMap())
                        return@setMethodCallHandler
                    }
                    if (enabled) {
                        MeshBackgroundSyncStore.setEnabledFor(context, userId)
                        if (!MeshBackgroundSyncService.start(context)) {
                            MeshBackgroundSyncStore.clear(context)
                            MeshBackgroundSyncService.stop(context)
                        }
                    } else {
                        MeshBackgroundSyncStore.clear(context)
                        MeshBackgroundSyncService.stop(context)
                    }
                    result.success(stateFor(userId).toMap())
                }
                METHOD_STOP -> {
                    MeshBackgroundSyncService.stop(context)
                    result.success(null)
                }
                METHOD_REQUEST_BATTERY_EXEMPTION ->
                    result.success(requestBatteryExemption())
                else -> result.notImplemented()
            }
        }
    }

    private fun stateFor(userId: String): MeshBackgroundSyncState {
        val optedIn =
            userId.isNotEmpty() &&
                MeshBackgroundSyncStore.isOptedInFor(context, userId)
        return MeshBackgroundSyncState(
            optedIn = optedIn,
            batteryExempt = isBatteryExempt(),
            running = optedIn && MeshBackgroundSyncService.isRunning,
        )
    }

    private fun disabledState(): MeshBackgroundSyncState =
        MeshBackgroundSyncState(
            optedIn = false,
            batteryExempt = isBatteryExempt(),
            running = false,
        )

    private fun isBatteryExempt(): Boolean {
        val power = context.getSystemService(PowerManager::class.java) ?: return false
        return power.isIgnoringBatteryOptimizations(context.packageName)
    }

    @SuppressLint("BatteryLife")
    private fun requestBatteryExemption(): Boolean {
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
        private const val METHOD_SET_ENABLED = "setEnabled"
        private const val METHOD_STOP = "stop"
        private const val METHOD_REQUEST_BATTERY_EXEMPTION = "requestBatteryExemption"
    }
}
