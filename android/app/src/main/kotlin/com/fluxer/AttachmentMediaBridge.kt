package com.fluxer

import android.app.Activity
import android.content.ContentResolver
import android.content.ContentUris
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.database.Cursor
import android.graphics.Bitmap
import android.media.MediaMetadataRetriever
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import android.provider.MediaStore
import android.util.Log
import android.webkit.MimeTypeMap
import androidx.annotation.RequiresApi
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileInputStream
import java.io.IOException
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import kotlin.math.max
import kotlin.math.roundToInt

class AttachmentMediaBridge(
    private val activity: Activity,
) {
    private val context: Context
        get() = activity.applicationContext
    private val mainHandler = Handler(Looper.getMainLooper())
    private val pendingDeleteRequests = mutableMapOf<Int, PendingDeleteRequest>()
    private var nextDeleteRequestCode = 41000

    private data class PendingDeleteRequest(
        val result: MethodChannel.Result,
        val path: String?,
        val uri: Uri,
    )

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
                    deleteUserStorageFile(path, result)
                }
                METHOD_DELETE_USER_STORAGE_URI -> {
                    val uri = call.argument<String>("uri")?.trim().orEmpty()
                    runAsync(result) { deleteMediaStoreUri(uri) }
                }
                METHOD_DELETE_SOURCE_URI -> {
                    val uri = call.argument<String>("uri")?.trim().orEmpty()
                    runAsync(result) { deleteSourceUri(uri) }
                }
                METHOD_VIDEO_THUMBNAIL -> {
                    val path = call.argument<String>("path")?.trim().orEmpty()
                    val size = call.argument<Number>("size")?.toInt() ?: 300
                    if (path.isEmpty()) {
                        result.success(null)
                    } else {
                        runAsync(result) { videoThumbnail(path, size) }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun runAsync(result: MethodChannel.Result, action: () -> Any?) {
        Thread {
            val value = try {
                action()
            } catch (error: Exception) {
                Log.w(TAG, "Attachment media operation failed", error)
                null
            }
            mainHandler.post { result.success(value) }
        }.start()
    }

    private fun videoThumbnail(path: String, requestedSize: Int): ByteArray? {
        val file = File(path)
        if (!file.isFile) {
            return null
        }
        val retriever = MediaMetadataRetriever()
        try {
            retriever.setDataSource(file.absolutePath)
            val frame =
                retriever.getFrameAtTime(0, MediaMetadataRetriever.OPTION_CLOSEST_SYNC)
                    ?: return null
            try {
                val maxSize = requestedSize.coerceIn(64, 1024)
                val longestSide = max(frame.width, frame.height)
                val scale =
                    if (longestSide > maxSize) {
                        maxSize.toFloat() / longestSide
                    } else {
                        1f
                    }
                val width = max(1, (frame.width * scale).roundToInt())
                val height = max(1, (frame.height * scale).roundToInt())
                val scaled =
                    if (width == frame.width && height == frame.height) {
                        frame
                    } else {
                        Bitmap.createScaledBitmap(frame, width, height, true)
                    }
                try {
                    val output = ByteArrayOutputStream()
                    scaled.compress(Bitmap.CompressFormat.JPEG, 82, output)
                    return output.toByteArray()
                } finally {
                    if (scaled !== frame) {
                        scaled.recycle()
                    }
                }
            } finally {
                frame.recycle()
            }
        } catch (_: Exception) {
            return null
        } finally {
            try {
                retriever.release()
            } catch (_: Exception) {
            }
        }
    }

    private fun mediaStorePathForId(id: String): String? {
        if (id.isEmpty()) {
            return null
        }
        if (id.startsWith("content://")) {
            return queryMediaStorePath(Uri.parse(id))
        }
        val selection = "${MediaStore.MediaColumns._ID} = ?"
        val args = arrayOf(id)
        for (collection in mediaStoreCollections()) {
            try {
                val path =
                    context.contentResolver
                        .query(collection, pathProjection(), selection, args, null)
                        ?.use { cursor ->
                            if (!cursor.moveToFirst()) {
                                return@use null
                            }
                            mediaStorePathFromCursor(cursor)
                        }
                if (!path.isNullOrBlank()) {
                    return path
                }
            } catch (_: Exception) {
            }
        }
        return null
    }

    private fun mediaStorePathFromCursor(
        cursor: Cursor,
        fallbackRelativePath: String? = null,
        fallbackDisplayName: String? = null,
    ): String? {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val displayName =
                cursor
                    .stringAt(cursor.getColumnIndex(MediaStore.MediaColumns.DISPLAY_NAME))
                    ?.trim()
                    .orEmpty()
                    .ifEmpty { fallbackDisplayName?.trim().orEmpty() }
            val relativePath =
                cursor
                    .stringAt(cursor.getColumnIndex(MediaStore.MediaColumns.RELATIVE_PATH))
                    ?.trim()
                    .orEmpty()
                    .ifEmpty { fallbackRelativePath?.trim().orEmpty() }
            if (displayName.isEmpty() || relativePath.isEmpty()) {
                return null
            }
            val directory =
                File(
                    Environment.getExternalStorageDirectory(),
                    relativePath.trimStart('/').trimEnd('/'),
                )
            return File(directory, displayName).absolutePath
        }
        val dataPath =
            cursor.stringAt(cursor.getColumnIndex(MediaStore.MediaColumns.DATA))?.trim()
        return dataPath?.ifEmpty { null }
    }

    private fun Cursor.stringAt(index: Int): String? =
        if (index >= 0) getString(index) else null

    private fun pathProjection(): Array<String> =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            arrayOf(
                MediaStore.MediaColumns.DISPLAY_NAME,
                MediaStore.MediaColumns.RELATIVE_PATH,
            )
        } else {
            arrayOf(MediaStore.MediaColumns.DATA)
        }

    private fun mediaStoreIdForPath(path: String): String? {
        val match = findMediaStoreMatch(path) ?: return null
        return try {
            ContentUris
                .withAppendedId(match.collection, match.id.toLong())
                .toString()
        } catch (_: Exception) {
            match.id
        }
    }

    private data class MediaStoreMatch(
        val collection: Uri,
        val id: String,
    )

    private data class RelativeMediaPath(
        val normalizedPath: String,
        val relativeDirectory: String,
        val displayName: String,
    )

    private fun findMediaStoreMatch(path: String): MediaStoreMatch? {
        if (path.isEmpty()) {
            return null
        }
        val relative = relativeMediaStorePath(path) ?: return null
        val resolver = context.contentResolver
        for (collection in mediaStoreCollections()) {
            try {
                val match = findMediaStoreMatchInCollection(resolver, collection, relative)
                if (match != null) {
                    return match
                }
            } catch (_: Exception) {
            }
        }
        return null
    }

    private fun relativeMediaStorePath(path: String): RelativeMediaPath? {
        val normalized = File(path).absolutePath
        val root =
            Environment.getExternalStorageDirectory().absolutePath.trimEnd(File.separatorChar)
        val prefix = root + File.separator
        if (!normalized.startsWith(prefix)) {
            return null
        }
        val relative = normalized.substring(prefix.length).replace('\\', '/')
        val slash = relative.lastIndexOf('/')
        val relativeDirectory = if (slash >= 0) relative.substring(0, slash + 1) else "/"
        val displayName = if (slash >= 0) relative.substring(slash + 1) else relative
        if (displayName.isEmpty()) {
            return null
        }
        return RelativeMediaPath(normalized, relativeDirectory, displayName)
    }

    private fun findMediaStoreMatchInCollection(
        resolver: ContentResolver,
        collection: Uri,
        relative: RelativeMediaPath,
    ): MediaStoreMatch? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            val projection = arrayOf(MediaStore.MediaColumns._ID)
            val selection = "${MediaStore.MediaColumns.DATA} = ?"
            return resolver
                .query(
                    collection,
                    projection,
                    selection,
                    arrayOf(relative.normalizedPath),
                    null,
                )
                ?.use { cursor ->
                    if (!cursor.moveToFirst()) {
                        return@use null
                    }
                    val index = cursor.getColumnIndex(MediaStore.MediaColumns._ID)
                    if (index < 0) {
                        null
                    } else {
                        MediaStoreMatch(collection, cursor.getLong(index).toString())
                    }
                }
        }
        val projection =
            arrayOf(
                MediaStore.MediaColumns._ID,
                MediaStore.MediaColumns.DISPLAY_NAME,
                MediaStore.MediaColumns.RELATIVE_PATH,
            )
        val selection = "${MediaStore.MediaColumns.DISPLAY_NAME} = ?"
        val expectedDirectory = relative.relativeDirectory.trim('/')
        return resolver
            .query(
                collection,
                projection,
                selection,
                arrayOf(relative.displayName),
                null,
            )
            ?.use { cursor ->
                val idIndex = cursor.getColumnIndex(MediaStore.MediaColumns._ID)
                val relativeIndex =
                    cursor.getColumnIndex(MediaStore.MediaColumns.RELATIVE_PATH)
                if (idIndex < 0 || relativeIndex < 0) {
                    return@use null
                }
                while (cursor.moveToNext()) {
                    val actualDirectory =
                        cursor.getString(relativeIndex)?.trim('/').orEmpty()
                    if (!actualDirectory.equals(expectedDirectory, ignoreCase = true)) {
                        continue
                    }
                    return@use MediaStoreMatch(
                        collection,
                        cursor.getLong(idIndex).toString(),
                    )
                }
                null
            }
    }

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
            val savedPath = queryMediaStorePath(uri, relativePath, displayName, collection)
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
        } catch (error: Exception) {
            Log.w(TAG, "Failed to save attachment to MediaStore", error)
            try {
                resolver.delete(uri, null, null)
            } catch (_: Exception) {
            }
            return null
        }
    }

    private fun queryMediaStorePath(
        uri: Uri,
        relativePath: String = "",
        displayName: String = "",
        collection: Uri? = null,
    ): String? {
        try {
            val path =
                context.contentResolver
                    .query(uri, pathProjection(), null, null, null)
                    ?.use { cursor ->
                        if (!cursor.moveToFirst()) {
                            return@use null
                        }
                        mediaStorePathFromCursor(cursor, relativePath, displayName)
                    }
            if (!path.isNullOrBlank()) {
                return path
            }
        } catch (_: Exception) {
        }
        val id = uri.lastPathSegment?.trim().orEmpty()
        if (collection != null && id.isNotEmpty()) {
            try {
                val path =
                    context.contentResolver
                        .query(
                            collection,
                            pathProjection(),
                            "${MediaStore.MediaColumns._ID} = ?",
                            arrayOf(id),
                            null,
                        )
                        ?.use { cursor ->
                            if (!cursor.moveToFirst()) {
                                return@use null
                            }
                            mediaStorePathFromCursor(cursor, relativePath, displayName)
                        }
                if (!path.isNullOrBlank()) {
                    return path
                }
            } catch (_: Exception) {
            }
        }
        return null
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

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        val pending = pendingDeleteRequests.remove(requestCode) ?: return false
        if (resultCode != Activity.RESULT_OK) {
            pending.result.success(false)
            return true
        }
        Thread {
            val pathGone = pending.path?.let { !File(it).exists() }
            val deleted = pathGone ?: uriIsGone(pending.uri)
            mainHandler.post { pending.result.success(deleted) }
        }.start()
        return true
    }

    private fun deleteUserStorageFile(path: String, result: MethodChannel.Result) {
        if (path.isEmpty()) {
            result.success(false)
            return
        }
        val normalized = File(path).absolutePath
        if (isAppOwnedPath(normalized)) {
            if (!File(normalized).exists()) {
                result.success(true)
                return
            }
            runAsync(result) { deleteFileDirectly(normalized, scanAfterDelete = false) }
            return
        }
        Thread {
            if (tryDeleteOwnedMediaStoreEntry(normalized)) {
                mainHandler.post { result.success(true) }
                return@Thread
            }
            val uri =
                findMediaStoreUri(normalized)
                    ?: scanPathForUri(normalized)
            if (uri != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                mainHandler.post {
                    requestDeleteWithConsent(normalized, uri, result)
                }
                return@Thread
            }
            val deleted = deleteMediaStoreFileForPath(normalized)
            mainHandler.post { result.success(deleted) }
        }.start()
    }

    @RequiresApi(Build.VERSION_CODES.R)
    private fun requestDeleteWithConsent(
        path: String,
        uri: Uri,
        result: MethodChannel.Result,
    ) {
        if (activity.isFinishing || activity.isDestroyed) {
            result.success(false)
            return
        }
        val pendingIntent =
            try {
                MediaStore.createDeleteRequest(context.contentResolver, listOf(uri))
            } catch (error: Exception) {
                Log.w(TAG, "Unable to create delete request for $path", error)
                result.success(false)
                return
            }
        val requestCode = nextDeleteRequestCode++
        pendingDeleteRequests[requestCode] =
            PendingDeleteRequest(
                result = result,
                path = path,
                uri = uri,
            )
        try {
            activity.startIntentSenderForResult(
                pendingIntent.intentSender,
                requestCode,
                null,
                0,
                0,
                0,
            )
        } catch (error: Exception) {
            pendingDeleteRequests.remove(requestCode)
            Log.w(TAG, "Unable to start delete confirmation for $path", error)
            result.success(false)
        }
    }

    private fun findMediaStoreUri(path: String): Uri? {
        val match = findMediaStoreMatch(path) ?: return null
        return try {
            ContentUris.withAppendedId(match.collection, match.id.toLong())
        } catch (_: Exception) {
            null
        }
    }

    private fun scanPathForUri(path: String): Uri? {
        val file = File(path)
        if (!file.exists() || !file.isFile) {
            return null
        }
        val latch = CountDownLatch(1)
        val scannedUri = arrayOfNulls<Uri>(1)
        try {
            MediaScannerConnection.scanFile(
                context,
                arrayOf(path),
                null,
                object : MediaScannerConnection.OnScanCompletedListener {
                    override fun onScanCompleted(path: String?, uri: Uri?) {
                        scannedUri[0] = uri
                        latch.countDown()
                    }
                },
            )
            if (!latch.await(5, TimeUnit.SECONDS)) {
                return null
            }
        } catch (_: Exception) {
            return null
        }
        return scannedUri[0]
    }

    private fun deleteSourceUri(uriValue: String): Boolean {
        val uri = parseContentUri(uriValue) ?: return false
        val resolver = context.contentResolver
        if (uriIsGone(uri)) {
            return true
        }
        try {
            if (DocumentsContract.deleteDocument(resolver, uri)) {
                return true
            }
        } catch (error: Exception) {
            Log.w(TAG, "Document delete failed for $uriValue", error)
        }
        try {
            if (resolver.delete(uri, null, null) > 0) {
                return true
            }
        } catch (error: Exception) {
            Log.w(TAG, "Content delete failed for $uriValue", error)
        }
        return uriIsGone(uri)
    }

    private fun parseContentUri(uriValue: String): Uri? {
        if (uriValue.isEmpty()) {
            return null
        }
        val uri =
            try {
                Uri.parse(uriValue)
            } catch (_: Exception) {
                return null
            }
        return if (uri.scheme == "content") uri else null
    }

    private fun uriIsGone(uri: Uri): Boolean {
        return try {
            val cursor =
                context.contentResolver.query(
                    uri,
                    null,
                    null,
                    null,
                    null,
                ) ?: return false
            cursor.use { !it.moveToFirst() }
        } catch (_: Exception) {
            false
        }
    }

    private fun tryDeleteOwnedMediaStoreEntry(path: String): Boolean {
        if (path.isEmpty() || !File(path).exists()) {
            return false
        }
        val match = findMediaStoreMatch(path) ?: return false
        val itemUri =
            try {
                ContentUris.withAppendedId(match.collection, match.id.toLong())
            } catch (_: Exception) {
                return false
            }
        return try {
            context.contentResolver.delete(itemUri, null, null) > 0
        } catch (_: Exception) {
            false
        }
    }

    private fun deleteMediaStoreFileForPath(path: String): Boolean {
        if (path.isEmpty()) {
            return false
        }
        val normalized = File(path).absolutePath
        if (isAppOwnedPath(normalized)) {
            if (!File(normalized).exists()) {
                return true
            }
            return deleteFileDirectly(normalized, scanAfterDelete = false)
        }
        val match = findMediaStoreMatch(normalized)
        if (match != null) {
            try {
                val deleted =
                    context.contentResolver.delete(
                        match.collection,
                        "${MediaStore.MediaColumns._ID} = ?",
                        arrayOf(match.id),
                    )
                if (deleted > 0) {
                    return true
                }
            } catch (error: Exception) {
                Log.w(TAG, "MediaStore delete failed for $normalized", error)
            }
            try {
                val itemUri =
                    ContentUris.withAppendedId(match.collection, match.id.toLong())
                if (context.contentResolver.delete(itemUri, null, null) > 0) {
                    return true
                }
            } catch (error: Exception) {
                Log.w(TAG, "MediaStore URI delete failed for $normalized", error)
            }
        }
        val deleted =
            deleteFileDirectly(
                normalized,
                scanAfterDelete = Build.VERSION.SDK_INT < Build.VERSION_CODES.Q,
            )
        if (!deleted) {
            Log.w(TAG, "Unable to delete user storage file: $normalized")
        }
        return deleted
    }

    private fun deleteFileDirectly(path: String, scanAfterDelete: Boolean): Boolean {
        return try {
            val file = File(path)
            if (!file.exists() || !file.isFile) {
                return false
            }
            if (!file.delete()) {
                return false
            }
            if (scanAfterDelete) {
                try {
                    MediaScannerConnection.scanFile(context, arrayOf(path), null, null)
                } catch (_: Exception) {
                }
            }
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun isAppOwnedPath(path: String): Boolean {
        val roots = mutableListOf<String>()
        roots.add(context.filesDir.absolutePath)
        roots.add(context.cacheDir.absolutePath)
        roots.add(context.noBackupFilesDir.absolutePath)
        roots.add(context.codeCacheDir.absolutePath)
        val dataDir = context.applicationInfo.dataDir
        if (!dataDir.isNullOrBlank()) {
            roots.add(dataDir)
        }
        context.getExternalFilesDir(null)?.let { roots.add(it.absolutePath) }
        context.getExternalCacheDir()?.let { roots.add(it.absolutePath) }
        return roots.any { root ->
            val normalizedRoot = root.trimEnd(File.separatorChar)
            path == normalizedRoot || path.startsWith(normalizedRoot + File.separator)
        }
    }

    private fun deleteMediaStoreUri(uriValue: String): Boolean {
        if (uriValue.isEmpty()) {
            return false
        }
        val uri =
            try {
                Uri.parse(uriValue)
            } catch (_: Exception) {
                return false
            }
        if (uri.scheme != "content") {
            return false
        }
        try {
            if (context.contentResolver.delete(uri, null, null) > 0) {
                return true
            }
        } catch (error: Exception) {
            Log.w(TAG, "MediaStore URI delete failed for $uriValue", error)
        }
        return try {
            val cursor =
                context.contentResolver.query(
                    uri,
                    arrayOf(MediaStore.MediaColumns._ID),
                    null,
                    null,
                    null,
                ) ?: return false
            cursor.use { !it.moveToFirst() }
        } catch (_: Exception) {
            false
        }
    }

    companion object {
        private const val TAG = "FluxerAttachmentMedia"
        private const val CHANNEL_NAME = "fluxer_app/attachment_media"
        private const val METHOD_MEDIA_STORE_ID_FOR_PATH = "mediaStoreIdForPath"
        private const val METHOD_MEDIA_STORE_PATH_FOR_ID = "mediaStorePathForId"
        private const val METHOD_SAVE_TO_USER_STORAGE = "saveToUserStorage"
        private const val METHOD_DELETE_USER_STORAGE_FILE = "deleteUserStorageFile"
        private const val METHOD_DELETE_USER_STORAGE_URI = "deleteUserStorageUri"
        private const val METHOD_DELETE_SOURCE_URI = "deleteSourceUri"
        private const val METHOD_VIDEO_THUMBNAIL = "videoThumbnail"
    }
}
