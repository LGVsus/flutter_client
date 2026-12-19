package com.fluxer.mesh

import android.os.Handler
import android.os.Looper
import dev.fluxer.mesh.MeshCryptoException
import dev.fluxer.mesh.MeshEventException
import dev.fluxer.mesh.json.JsonParseException
import dev.fluxer.mesh.sync.MeshContentException
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.RejectedExecutionException

class FluxerMeshPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private var channel: MethodChannel? = null
    private var controller: MeshNodeController? = null
    private var executor: ExecutorService? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        ensureMeshCryptoProvider()
        controller = MeshNodeController(binding.applicationContext)
        executor = Executors.newSingleThreadExecutor()
        channel =
            MethodChannel(binding.binaryMessenger, CHANNEL_NAME).also {
                it.setMethodCallHandler(this)
            }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
        val oldExecutor = executor
        val oldController = controller
        executor = null
        controller = null
        if (oldExecutor != null) {
            try {
                oldExecutor.execute { oldController?.close() }
            } catch (_: RejectedExecutionException) {
                oldController?.close()
            }
            oldExecutor.shutdown()
        }
    }

    override fun onMethodCall(
        call: MethodCall,
        result: MethodChannel.Result,
    ) {
        if (call.method !in SUPPORTED_METHODS) {
            result.notImplemented()
            return
        }
        val controller = controller
        val executor = executor
        if (controller == null || executor == null) {
            result.error("not_initialized", "Fluxer mesh plugin is detached", null)
            return
        }
        val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any?>()
        executor.execute {
            try {
                val value =
                    when (call.method) {
                        "initialize" ->
                            controller.initialize(
                                requestedUserId = args.requireString("user_id"),
                                requestedRelayUrl = args.requireString("relay_url"),
                            )
                        "status" -> controller.status()
                        "register" -> controller.register(args.requireString("registration_secret"))
                        "trustNode" ->
                            controller.trustNode(
                                nodeId = args.requireString("node_id"),
                                signingPublicKey = args.requireString("signing_public_key"),
                            )
                        "createGroup" ->
                            controller.createGroup(
                                kind = args.requireString("kind"),
                                name = args.requireString("name"),
                            )
                        "listGroups" -> controller.listGroups()
                        "createGroupInvite" ->
                            controller.createGroupInvite(
                                spaceId = args.requireString("space_id"),
                                recipientNodeId = args.requireString("recipient_node_id"),
                                recipientEncryptionPublicKey =
                                    args.requireString("recipient_encryption_public_key"),
                            )
                        "acceptGroupInvite" ->
                            controller.acceptGroupInvite(args.requireString("invite_json"))
                        "createMessage" ->
                            controller.createMessage(
                                spaceId = args.requireString("space_id"),
                                content = args.requireText("content"),
                            )
                        "listMessages" -> controller.listMessages(args.requireString("space_id"))
                        "publishPending" -> controller.publishPending()
                        "pullOrigin" -> controller.pullOrigin(args.requireString("origin"))
                        "sync" -> controller.sync(args.optionalStringList("origins"))
                        "requeueOutbox" ->
                            controller.requeueOutbox(args.requireString("event_id"))
                        "retryInbox" -> controller.retryInbox(args.optionalInt("limit") ?: 100)
                        "transferStats" -> controller.transferStats()
                        else -> throw MeshCallException("method_not_found", "Unknown mesh method")
                    }
                mainHandler.post { result.success(value) }
            } catch (error: MeshCallException) {
                postError(result, error.code, error.message)
            } catch (error: MeshEventException) {
                postError(result, error.code, error.message)
            } catch (error: MeshCryptoException) {
                postError(result, error.code, error.message)
            } catch (error: MeshContentException) {
                postError(result, error.code, error.message)
            } catch (error: JsonParseException) {
                postError(result, "invalid_json", error.message)
            } catch (error: IllegalArgumentException) {
                postError(result, "invalid_args", error.message)
            } catch (error: Exception) {
                postError(result, "mesh_error", error.message ?: error.javaClass.simpleName)
            }
        }
    }

    private fun postError(
        result: MethodChannel.Result,
        code: String,
        message: String?,
    ) {
        mainHandler.post { result.error(code, message ?: code, null) }
    }

    private fun Map<*, *>.requireString(key: String): String {
        val value = this[key] as? String
        if (value.isNullOrBlank()) {
            throw MeshCallException("invalid_args", "$key is required")
        }
        return value
    }

    private fun Map<*, *>.requireText(key: String): String =
        this[key] as? String ?: throw MeshCallException("invalid_args", "$key is required")

    private fun Map<*, *>.optionalStringList(key: String): List<String>? {
        if (!containsKey(key) || this[key] == null) return null
        val raw = this[key] as? List<*> ?: throw MeshCallException("invalid_args", "$key must be a list")
        return raw.map { value ->
            value as? String ?: throw MeshCallException("invalid_args", "$key must contain strings")
        }
    }

    private fun Map<*, *>.optionalInt(key: String): Int? {
        if (!containsKey(key) || this[key] == null) return null
        return (this[key] as? Number)?.toInt()
            ?: throw MeshCallException("invalid_args", "$key must be an integer")
    }

    private companion object {
        const val CHANNEL_NAME = "fluxer_app/mesh"

        val SUPPORTED_METHODS =
            setOf(
                "initialize",
                "status",
                "register",
                "trustNode",
                "createGroup",
                "listGroups",
                "createGroupInvite",
                "acceptGroupInvite",
                "createMessage",
                "listMessages",
                "publishPending",
                "pullOrigin",
                "sync",
                "requeueOutbox",
                "retryInbox",
                "transferStats",
            )
    }
}
