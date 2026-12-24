package com.fluxer

import android.content.ContentValues
import android.content.Context
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.webkit.MimeTypeMap
import androidx.annotation.RequiresApi
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.io.IOException

class AttachmentMediaBridge(
    private val context: Context,
) {
    private val mainHandler = Handler(Looper.getMainLooper())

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
                METHOD_SAVE_TO_USER_STORAGE -> {
                    val sourcePath = call.argument<String>("sourcePath")?.trim().orEmpty()
                    val filename = call.argument<String>("filename")?.trim().orEmpty()
                    val contentType = call.argument<String>("contentType")?.trim().orEmpty()
                    val category = call.argument<String>("category")?.trim().orEmpty()
                    runAsync(result) {
                        saveToUserStorage(sourcePath, filename, contentType, category)
                    }
                }
                METHOD_DELETE_USER_STORAGE_FILE -> {
                    val path = call.argument<String>("path")?.trim().orEmpty()
                    runAsync(result) { deleteMediaStoreFileForPath(path) }
                }
                METHOD_DELETE_USER_STORAGE_URI -> {
                    val uri = call.argument<String>("uri")?.trim().orEmpty()
                    runAsync(result) { deleteMediaStoreUri(uri) }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun runAsync(result: MethodChannel.Result, action: () -> Any?) {
        Thread {
            val value = try {
                action()
            } catch (_: Exception) {
                null
            }
            mainHandler.post { result.success(value) }
        }.start()
    }

    private fun mediaStorePathForId(id: String): String? {
        if (id.isEmpty()) {
            return null
        }
        val projection = arrayOf(MediaStore.MediaColumns.DATA)
        val selection = "${MediaStore.MediaColumns._ID} = ?"
        val args = arrayOf(id)
        for (collection in galleryCollections()) {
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
        for (collection in galleryCollections()) {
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

    private fun galleryCollections(): Array<Uri> =
        arrayOf(
            MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
            MediaStore.Video.Media.EXTERNAL_CONTENT_URI,
        )

    private fun mediaStoreCollections(): List<Uri> {
        val collections =
            mutableListOf(
                MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
                MediaStore.Video.Media.EXTERNAL_CONTENT_URI,
                MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
            )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            addDownloadsCollection(collections)
        }
        return collections
    }

    @RequiresApi(Build.VERSION_CODES.Q)
    private fun addDownloadsCollection(collections: MutableList<Uri>) {
        collections.add(MediaStore.Downloads.EXTERNAL_CONTENT_URI)
    }

    private fun saveToUserStorage(
        sourcePath: String,
        filename: String,
        contentType: String,
        category: String,
    ): Map<String, String>? {
        if (sourcePath.isEmpty()) {
            return null
        }
        val source = File(sourcePath)
        if (!source.exists() || !source.isFile) {
            return null
        }
        val displayName = sanitizeDisplayName(filename, source.name)
        val mimeType = resolveMimeType(displayName, contentType)
        val kind = resolveKind(category, mimeType)
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            saveViaMediaStore(source, displayName, mimeType, kind)
        } else {
            saveLegacyPublicFile(source, displayName, mimeType, kind)
        }
    }

    private fun sanitizeDisplayName(filename: String, fallback: String): String {
        val normalizedFallback = fallback.replace('\\', '/').substringAfterLast('/').trim()
        val raw = filename.replace('\\', '/').substringAfterLast('/').trim()
        val base = raw.ifEmpty { normalizedFallback }
        val cleaned =
            buildString {
                for (char in base) {
                    if (char != '\u0000' && char != '/' && char != '\\') {
                        append(char)
                    }
                }
            }.trim()
        return if (cleaned.isEmpty() || cleaned == "." || cleaned == "..") {
            "attachment.bin"
        } else {
            cleaned
        }
    }

    private fun resolveMimeType(displayName: String, providedContentType: String): String {
        val provided =
            providedContentType
                .substringBefore(';')
                .trim()
                .lowercase()
        if (provided.isNotEmpty() && provided != "application/octet-stream") {
            return provided
        }
        val extension = displayName.substringAfterLast('.', "").lowercase()
        if (extension.isNotEmpty()) {
            val guessed = MimeTypeMap.getSingleton().getMimeTypeFromExtension(extension)
            if (!guessed.isNullOrEmpty()) {
                return guessed
            }
            when (extension) {
                "apk" -> return "application/vnd.android.package-archive"
                "zip" -> return "application/zip"
                "rar" -> return "application/vnd.rar"
                "7z" -> return "application/x-7z-compressed"
                "mp3" -> return "audio/mpeg"
                "wav" -> return "audio/wav"
                "ogg", "oga" -> return "audio/ogg"
                "opus" -> return "audio/opus"
                "flac" -> return "audio/flac"
                "m4a" -> return "audio/mp4"
                "aac" -> return "audio/aac"
                "mkv" -> return "video/x-matroska"
                "webm" -> return "video/webm"
                "heic" -> return "image/heic"
                "heif" -> return "image/heif"
            }
        }
        if (provided.isNotEmpty()) {
            return provided
        }
        return "application/octet-stream"
    }

    private fun resolveKind(category: String, mimeType: String): String {
        return when (category.lowercase()) {
            "image", "video", "audio" -> category.lowercase()
            else -> {
                when {
                    mimeType.startsWith("image/") -> "image"
                    mimeType.startsWith("video/") -> "video"
                    mimeType.startsWith("audio/") -> "audio"
                    else -> "file"
                }
            }
        }
    }

    @RequiresApi(Build.VERSION_CODES.Q)
    private fun saveViaMediaStore(
        source: File,
        displayName: String,
        mimeType: String,
        kind: String,
    ): Map<String, String>? {
        val collection: Uri
        val relativePath: String
        when (kind) {
            "image" -> {
                collection = MediaStore.Images.Media.EXTERNAL_CONTENT_URI
                relativePath = "Pictures/Fluxer/Attachments/"
            }
            "video" -> {
                collection = MediaStore.Video.Media.EXTERNAL_CONTENT_URI
                relativePath = "Movies/Fluxer/Attachments/"
            }
            "audio" -> {
                collection = MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
                relativePath = "Music/Fluxer/Attachments/"
            }
            else -> {
                collection = MediaStore.Downloads.EXTERNAL_CONTENT_URI
                relativePath = "Download/Fluxer/Attachments/"
            }
        }
        val resolver = context.contentResolver
        val values =
            ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, displayName)
                put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
                put(MediaStore.MediaColumns.RELATIVE_PATH, relativePath)
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
        val uri =
            try {
                resolver.insert(collection, values)
            } catch (_: Exception) {
                null
            } ?: return null
        try {
            val output =
                resolver.openOutputStream(uri)
                    ?: throw IOException("Unable to open attachment output stream")
            output.use { target ->
                FileInputStream(source).use { input ->
                    input.copyTo(target)
                }
            }
            val completed =
                ContentValues().apply {
                    put(MediaStore.MediaColumns.IS_PENDING, 0)
                }
            resolver.update(uri, completed, null, null)
            val savedPath = queryMediaStorePath(uri, relativePath)
            if (savedPath.isNullOrBlank()) {
                try {
                    resolver.delete(uri, null, null)
                } catch (_: Exception) {
                }
                return null
            }
            return mapOf(
                "path" to savedPath,
                "assetId" to uri.toString(),
            )
        } catch (_: Exception) {
            try {
                resolver.delete(uri, null, null)
            } catch (_: Exception) {
            }
            return null
        }
    }

    private fun queryMediaStorePath(uri: Uri, relativePath: String): String? {
        try {
            val projection = arrayOf(MediaStore.MediaColumns.DATA)
            val dataPath =
                context.contentResolver.query(uri, projection, null, null, null)?.use { cursor ->
                    if (!cursor.moveToFirst()) {
                        return@use null
                    }
                    val index = cursor.getColumnIndex(MediaStore.MediaColumns.DATA)
                    if (index < 0) null else cursor.getString(index)
                }
            if (!dataPath.isNullOrBlank()) {
                return dataPath
            }
        } catch (_: Exception) {
        }
        return try {
            val projection = arrayOf(MediaStore.MediaColumns.DISPLAY_NAME)
            val displayName =
                context.contentResolver.query(uri, projection, null, null, null)?.use { cursor ->
                    if (!cursor.moveToFirst()) {
                        return@use null
                    }
                    val index = cursor.getColumnIndex(MediaStore.MediaColumns.DISPLAY_NAME)
                    if (index < 0) null else cursor.getString(index)
                }
            if (displayName.isNullOrBlank()) {
                null
            } else {
                File(
                    Environment.getExternalStorageDirectory(),
                    relativePath.trimEnd('/') + File.separator + displayName,
                ).absolutePath
            }
        } catch (_: Exception) {
            null
        }
    }

    private fun saveLegacyPublicFile(
        source: File,
        displayName: String,
        mimeType: String,
        kind: String,
    ): Map<String, String>? {
        val directoryName =
            when (kind) {
                "image" -> Environment.DIRECTORY_PICTURES
                "video" -> Environment.DIRECTORY_MOVIES
                "audio" -> Environment.DIRECTORY_MUSIC
                else -> Environment.DIRECTORY_DOWNLOADS
            }
        val root =
            File(
                File(Environment.getExternalStoragePublicDirectory(directoryName), "Fluxer"),
                "Attachments",
            )
        if (!root.exists() && !root.mkdirs()) {
            return null
        }
        var target = File(root, displayName)
        val dotIndex = displayName.lastIndexOf('.')
        val stem = if (dotIndex > 0) displayName.substring(0, dotIndex) else displayName
        val extension = if (dotIndex > 0) displayName.substring(dotIndex) else ""
        var suffix = 1
        while (target.exists()) {
            target = File(root, "${stem}_${suffix}${extension}")
            suffix++
        }
        try {
            FileInputStream(source).use { input ->
                target.outputStream().use { output ->
                    input.copyTo(output)
                }
            }
        } catch (_: Exception) {
            if (target.exists()) {
                target.delete()
            }
            return null
        }
        try {
            MediaScannerConnection.scanFile(
                context,
                arrayOf(target.absolutePath),
                arrayOf(mimeType),
                null,
            )
        } catch (_: Exception) {
        }
        return mapOf(
            "path" to target.absolutePath,
            "assetId" to "",
        )
    }

    private fun deleteMediaStoreFileForPath(path: String): Boolean {
        if (path.isEmpty()) {
            return false
        }
        val projection = arrayOf(MediaStore.MediaColumns._ID)
        val selection = "${MediaStore.MediaColumns.DATA} = ?"
        val args = arrayOf(path)
        for (collection in mediaStoreCollections()) {
            try {
                val id =
                    context.contentResolver
                        .query(collection, projection, selection, args, null)
                        ?.use { cursor ->
                            if (!cursor.moveToFirst()) {
                                return@use null
                            }
                            val index = cursor.getColumnIndex(MediaStore.MediaColumns._ID)
                            if (index < 0) null else cursor.getLong(index).toString()
                        } ?: continue
                val deleted =
                    context.contentResolver.delete(
                        collection,
                        "${MediaStore.MediaColumns._ID} = ?",
                        arrayOf(id),
                    )
                if (deleted > 0) {
                    return true
                }
            } catch (_: Exception) {
            }
        }
        try {
            val file = File(path)
            if (file.exists() && file.delete()) {
                try {
                    MediaScannerConnection.scanFile(context, arrayOf(path), null, null)
                } catch (_: Exception) {
                }
                return true
            }
        } catch (_: Exception) {
        }
        return false
    }

    private fun deleteMediaStoreUri(uriValue: String): Boolean {
        if (uriValue.isEmpty()) {
            return false
        }
        return try {
            val uri = Uri.parse(uriValue)
            if (uri.scheme != "content") {
                return false
            }
            context.contentResolver.delete(uri, null, null) > 0
        } catch (_: Exception) {
            false
        }
    }

    companion object {
        private const val CHANNEL_NAME = "fluxer_app/attachment_media"
        private const val METHOD_MEDIA_STORE_ID_FOR_PATH = "mediaStoreIdForPath"
        private const val METHOD_MEDIA_STORE_PATH_FOR_ID = "mediaStorePathForId"
        private const val METHOD_SAVE_TO_USER_STORAGE = "saveToUserStorage"
        private const val METHOD_DELETE_USER_STORAGE_FILE = "deleteUserStorageFile"
        private const val METHOD_DELETE_USER_STORAGE_URI = "deleteUserStorageUri"
    }
}
