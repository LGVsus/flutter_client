package com.fluxer

import android.content.Context
import android.content.SharedPreferences

internal object MeshBackgroundSyncStore {
    private const val PREFS_NAME = "fluxer_mesh_background_sync"
    private const val KEY_ENABLED = "enabled"
    private const val KEY_USER_ID = "user_id"

    fun optedInUserId(context: Context): String? {
        val prefs = prefs(context)
        if (!prefs.getBoolean(KEY_ENABLED, false)) {
            return null
        }
        return prefs.getString(KEY_USER_ID, null)?.takeIf { it.isNotBlank() }
    }

    fun isOptedInFor(context: Context, userId: String): Boolean =
        optedInUserId(context) == userId

    fun setEnabledFor(context: Context, userId: String) {
        prefs(context)
            .edit()
            .putBoolean(KEY_ENABLED, true)
            .putString(KEY_USER_ID, userId)
            .apply()
    }

    fun clear(context: Context) {
        prefs(context).edit().clear().apply()
    }

    private fun prefs(context: Context): SharedPreferences =
        context.applicationContext.getSharedPreferences(
            PREFS_NAME,
            Context.MODE_PRIVATE,
        )
}
