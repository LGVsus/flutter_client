package com.fluxer

import android.content.Context
import android.provider.MediaStore
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class AttachmentMediaBridge(
    private val context: Context,
) {
    fun register(flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_NAME,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                METHOD_MEDIA_STORE_ID_FOR_PATH -> {
                    val path = call.argument<String>("path")?.trim().orEmpty()
                    result.success(mediaStoreIdForPath(path))
                }
                METHOD_MEDIA_STORE_PATH_FOR_ID -> {
                    val id = call.argument<String>("id")?.trim().orEmpty()
                    result.success(mediaStorePathForId(id))
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun mediaStorePathForId(id: String): String? {
        if (id.isEmpty()) {
            return null
        }
        val projection = arrayOf(MediaStore.MediaColumns.DATA)
        val selection = "${MediaStore.MediaColumns._ID} = ?"
        val args = arrayOf(id)
        val collections =
            arrayOf(
                MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
                MediaStore.Video.Media.EXTERNAL_CONTENT_URI,
            )
        for (collection in collections) {
            try {
                context.contentResolver
                    .query(collection, projection, selection, args, null)
                    ?.use { cursor ->
                        if (cursor.moveToFirst()) {
                            val index =
                                cursor.getColumnIndexOrThrow(MediaStore.MediaColumns.DATA)
                            val path = cursor.getString(index)
                            if (!path.isNullOrBlank()) {
                                return path
                            }
                        }
                    }
            } catch (_: Exception) {
            }
        }
        return null
    }

    private fun mediaStoreIdForPath(path: String): String? {
        if (path.isEmpty()) {
            return null
        }
        val projection = arrayOf(MediaStore.MediaColumns._ID)
        val selection = "${MediaStore.MediaColumns.DATA} = ?"
        val args = arrayOf(path)
        val collections =
            arrayOf(
                MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
                MediaStore.Video.Media.EXTERNAL_CONTENT_URI,
            )
        for (collection in collections) {
            try {
                context.contentResolver
                    .query(collection, projection, selection, args, null)
                    ?.use { cursor ->
                        if (cursor.moveToFirst()) {
                            val index =
                                cursor.getColumnIndexOrThrow(MediaStore.MediaColumns._ID)
                            return cursor.getLong(index).toString()
                        }
                    }
            } catch (_: Exception) {
            }
        }
        return null
    }

    companion object {
        private const val CHANNEL_NAME = "fluxer_app/attachment_media"
        private const val METHOD_MEDIA_STORE_ID_FOR_PATH = "mediaStoreIdForPath"
        private const val METHOD_MEDIA_STORE_PATH_FOR_ID = "mediaStorePathForId"
    }
}
