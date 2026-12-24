package com.fluxer

import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.security.MessageDigest
import java.util.concurrent.Executors

class MeshContentHashBridge {
    fun register(flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_NAME,
        ).setMethodCallHandler { call, result ->
            if (call.method != METHOD_MANIFEST) {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val path = call.argument<String>(ARG_PATH)
            val chunkSize = call.argument<Int>(ARG_CHUNK_SIZE) ?: 0
            if (path.isNullOrEmpty() || chunkSize <= 0 || chunkSize > MAX_CHUNK_SIZE) {
                mainHandler.post { result.success(null) }
                return@setMethodCallHandler
            }
            executor.execute {
                val manifest = runCatching { computeManifest(path, chunkSize) }.getOrNull()
                mainHandler.post { result.success(manifest) }
            }
        }
    }

    private fun computeManifest(path: String, chunkSize: Int): Map<String, Any> {
        val file = File(path)
        if (!file.isFile) {
            throw IllegalArgumentException("Not a file")
        }
        val wholeDigest = MessageDigest.getInstance(HASH_ALGORITHM)
        val chunkDigest = MessageDigest.getInstance(HASH_ALGORITHM)
        val chunkHashes = ArrayList<String>()
        val buffer = ByteArray(chunkSize)
        var total = 0L
        FileInputStream(file).use { input ->
            while (true) {
                var filled = 0
                while (filled < chunkSize) {
                    val read = input.read(buffer, filled, chunkSize - filled)
                    if (read < 0) {
                        break
                    }
                    if (read > 0) {
                        filled += read
                    }
                }
                if (filled == 0) {
                    break
                }
                chunkDigest.reset()
                chunkDigest.update(buffer, 0, filled)
                wholeDigest.update(buffer, 0, filled)
                chunkHashes.add(toHex(chunkDigest.digest()))
                total += filled
                if (filled < chunkSize) {
                    break
                }
            }
        }
        return linkedMapOf(
            "size" to total,
            "sha256" to toHex(wholeDigest.digest()),
            "chunkHashes" to chunkHashes,
        )
    }

    private fun toHex(bytes: ByteArray): String {
        val out = CharArray(bytes.size * 2)
        for (i in bytes.indices) {
            val value = bytes[i].toInt() and 0xFF
            out[i * 2] = HEX_DIGITS[value ushr 4]
            out[i * 2 + 1] = HEX_DIGITS[value and 0x0F]
        }
        return String(out)
    }

    companion object {
        private val mainHandler = Handler(Looper.getMainLooper())
        private val executor = Executors.newSingleThreadExecutor { runnable ->
            Thread(runnable, "fluxer-mesh-content-hash").apply { isDaemon = true }
        }

        const val CHANNEL_NAME = "fluxer_app/mesh_content_hash"
        const val METHOD_MANIFEST = "manifest"
        const val ARG_PATH = "path"
        const val ARG_CHUNK_SIZE = "chunkSize"
        private const val HASH_ALGORITHM = "SHA-256"
        private const val MAX_CHUNK_SIZE = 16 * 1024 * 1024
        private val HEX_DIGITS = "0123456789abcdef".toCharArray()
    }
}
