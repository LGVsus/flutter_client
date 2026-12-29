package com.fluxer.mesh

import android.os.Handler
import android.os.Looper
import dev.fluxer.mesh.MeshCryptoException
import dev.fluxer.mesh.MeshEventException
import dev.fluxer.mesh.json.JsonParseException
import dev.fluxer.mesh.sync.MESH_ATTACHMENT_DEFAULT_CHUNK_BYTES
import dev.fluxer.mesh.sync.MeshContentException
import dev.fluxer.mesh.sync.MeshOutgoingAttachment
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
    private var signalExecutor: ExecutorService? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        ensureMeshCryptoProvider()
        controller = MeshNodeController(binding.applicationContext)
        executor = Executors.newSingleThreadExecutor()
        signalExecutor = Executors.newFixedThreadPool(4)
        channel =
            MethodChannel(binding.binaryMessenger, CHANNEL_NAME).also {
                it.setMethodCallHandler(this)
            }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
        val oldExecutor = executor
        val oldSignalExecutor = signalExecutor
        val oldController = controller
        executor = null
        signalExecutor = null
        controller = null
        oldSignalExecutor?.shutdownNow()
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
        val signalExecutor = signalExecutor
        if (controller == null || executor == null || signalExecutor == null) {
            result.error("not_initialized", "Fluxer mesh plugin is detached", null)
            return
        }
        val args = call.arguments as? Map<*, *> ?: emptyMap<String, Any?>()
        val isSignalCall = call.method == "sendSignal" || call.method == "pollSignals"
        (if (isSignalCall) signalExecutor else executor).execute {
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
                        "sendSignal" -> {
                            controller.sendSignal(
                                to = args.requireString("to"),
                                payload = args.requireText("payload"),
                            )
                            true
                        }
                        "pollSignals" ->
                            controller.pollSignals(
                                limit = args.optionalInt("limit"),
                                waitMs = args.optionalLong("wait_ms"),
                            )
                        "signContentBytes" ->
                            controller.signContentBytes(args.requireBytes("data"))
                        "trustNode" -> {
                            controller.trustNode(
                                nodeId = args.requireString("node_id"),
                                signingPublicKey = args.requireString("signing_public_key"),
                            )
                            true
                        }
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
                        "acceptGroupInvite" -> {
                            controller.acceptGroupInvite(args.requireString("invite_json"))
                            true
                        }
                        "createMessage" ->
                            controller.createMessage(
                                spaceId = args.requireString("space_id"),
                                content = args.requireText("content"),
                                attachments = args.optionalAttachments("attachments"),
                            )
                        "listMessages" -> controller.listMessages(args.requireString("space_id"))
                        "attachmentStatus" ->
                            controller.attachmentStatus(
                                messageEventId = args.requireString("message_event_id"),
                                attachmentId = args.requireString("attachment_id"),
                            )
                        "getAttachmentData" ->
                            controller.getAttachmentData(
                                messageEventId = args.requireString("message_event_id"),
                                attachmentId = args.requireString("attachment_id"),
                            )
                        "serveAttachmentChunk" ->
                            controller.serveAttachmentChunk(
                                messageEventId = args.requireString("message_event_id"),
                                attachmentId = args.requireString("attachment_id"),
                                index = args.requireIndex("index"),
                            )
                        "storeAttachmentChunk" ->
                            controller.storeAttachmentChunk(
                                messageEventId = args.requireString("message_event_id"),
                                attachmentId = args.requireString("attachment_id"),
                                index = args.requireIndex("index"),
                                data = args.requireBytes("data"),
                            )
                        "finishAttachmentDownload" ->
                            controller.finishAttachmentDownload(
                                messageEventId = args.requireString("message_event_id"),
                                attachmentId = args.requireString("attachment_id"),
                            )
                        "setAttachmentSeeding" ->
                            controller.setAttachmentSeeding(
                                messageEventId = args.requireString("message_event_id"),
                                attachmentId = args.requireString("attachment_id"),
                                seeding =
                                    args["seeding"] as? Boolean
                                        ?: throw MeshCallException(
                                            "invalid_argument",
                                            "seeding must be a boolean",
                                        ),
                            )
                        "announceSeeder" -> {
                            controller.announceSeeder(
                                contentKey = args.requireString("content_key"),
                                descriptor = args.requireText("descriptor"),
                            )
                            true
                        }
                        "withdrawSeeder" -> {
                            controller.withdrawSeeder(args.requireString("content_key"))
                            true
                        }
                        "querySeeders" ->
                            controller.querySeeders(args.requireString("content_key"))
                        "announceSwarm" -> {
                            controller.announceSwarm(
                                contentKey = args.requireString("content_key"),
                                role = args.requireString("role"),
                                descriptor = args.requireText("descriptor"),
                                bitfield = args.optionalString("bitfield"),
                            )
                            true
                        }
                        "withdrawSwarm" -> {
                            controller.withdrawSwarm(args.requireString("content_key"))
                            true
                        }
                        "querySwarm" ->
                            controller.querySwarm(args.requireString("content_key"))
                        "publishPending" -> controller.publishPending()
                        "pullOrigin" -> controller.pullOrigin(args.requireString("origin"))
                        "sync" -> controller.sync(args.optionalStringList("origins"))
                        "miniSync" -> controller.miniSync(args.optionalStringList("origins"))
                        "requeueOutbox" ->
                            controller.requeueOutbox(args.requireString("event_id"))
                        "retryInbox" -> controller.retryInbox(args.optionalInt("limit") ?: 100)
                        "transferStats" -> controller.transferStats()
                        "setTrafficVisibility" ->
                            controller.setTrafficVisibility(
                                visible =
                                    args["visible"] as? Boolean
                                        ?: throw MeshCallException(
                                            "invalid_args",
                                            "visible must be a boolean",
                                        ),
                            )
                        "configureInbox" -> {
                            controller.configureInbox(
                                apiBaseUrl = args.requireString("api_base_url"),
                                authToken = args.requireString("auth_token"),
                            )
                            true
                        }
                        "registerInboxDevice" -> controller.registerInboxDevice()
                        "listInboxDevices" -> controller.listOwnInboxDevices()
                        "revokeInboxDevice" ->
                            controller.revokeInboxDevice(args.requireString("node_id"))
                        "hasOnlineInboxTarget" ->
                            controller.hasOnlineInboxTarget(
                                channelId = args.requireString("channel_id"),
                                recipientUserIds =
                                    args.optionalStringList("recipient_user_ids")
                                        ?: throw MeshCallException(
                                            "invalid_args",
                                            "recipient_user_ids is required",
                                        ),
                            )
                        "sendInboxMessage" ->
                            controller.sendInboxMessage(
                                spaceId = args.requireString("space_id"),
                                channelId = args.requireString("channel_id"),
                                recipientUserIds =
                                    args.optionalStringList("recipient_user_ids")
                                        ?: throw MeshCallException(
                                            "invalid_args",
                                            "recipient_user_ids is required",
                                        ),
                                kind = args.optionalString("kind") ?: "message",
                                bodyJson = args.requireText("body_json"),
                                messageId = args.optionalString("message_id"),
                                ttlMs = args.optionalLong("ttl_ms"),
                            )
                        "pullInbox" -> controller.pullInbox(args.optionalInt("limit"))
                        "openInboxEnvelope" ->
                            controller.openInboxEnvelope(args.requireText("envelope"))
                        "ackInbox" ->
                            controller.ackInbox(
                                senderNodeId = args.requireString("sender_node_id"),
                                messageId = args.requireString("message_id"),
                            )
                        else -> throw MeshCallException("method_not_found", "Unknown mesh method")
                    }
                val codecSafeValue = if (value is Unit) null else value
                mainHandler.post { result.success(codecSafeValue) }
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

    private fun Map<*, *>.optionalAttachments(key: String): List<MeshOutgoingAttachment> {
        if (!containsKey(key) || this[key] == null) return emptyList()
        val raw = this[key] as? List<*>
            ?: throw MeshCallException("invalid_args", "$key must be a list")
        return raw.mapIndexed { index, item ->
            val attachment = item as? Map<*, *>
                ?: throw MeshCallException("invalid_args", "$key[$index] must be an object")
            MeshOutgoingAttachment(
                filename = attachment.requireString("filename"),
                contentType = attachment.requireString("content_type"),
                data = attachment.requireBytes("data"),
                description = attachment.optionalString("description"),
                placeholder = attachment.optionalString("placeholder"),
                width = attachment.optionalInt("width"),
                height = attachment.optionalInt("height"),
                durationMs = attachment.optionalLong("duration_ms"),
                waveform = attachment.optionalString("waveform"),
                flags = attachment.optionalInt("flags") ?: 0,
                chunkSize =
                    attachment.optionalInt("chunk_size")
                        ?: MESH_ATTACHMENT_DEFAULT_CHUNK_BYTES,
            )
        }
    }

    private fun Map<*, *>.requireIndex(key: String): Int {
        val value =
            optionalInt(key)
                ?: throw MeshCallException("invalid_argument", "$key must be an integer")
        if (value < 0) throw MeshCallException("invalid_argument", "$key must not be negative")
        return value
    }

    private fun Map<*, *>.requireBytes(key: String): ByteArray =
        this[key] as? ByteArray
            ?: throw MeshCallException("invalid_args", "$key must be bytes")

    private fun Map<*, *>.optionalString(key: String): String? {
        if (!containsKey(key) || this[key] == null) return null
        return this[key] as? String
            ?: throw MeshCallException("invalid_args", "$key must be a string")
    }

    private fun Map<*, *>.optionalLong(key: String): Long? {
        if (!containsKey(key) || this[key] == null) return null
        val value = this[key]
        if (value !is Int && value !is Long) {
            throw MeshCallException("invalid_args", "$key must be an integer")
        }
        return (value as Number).toLong()
    }

    private fun Map<*, *>.optionalInt(key: String): Int? {
        if (!containsKey(key) || this[key] == null) return null
        val number = optionalLong(key) ?: return null
        if (number < Int.MIN_VALUE || number > Int.MAX_VALUE) {
            throw MeshCallException("invalid_args", "$key is out of range")
        }
        return number.toInt()
    }

    private companion object {
        const val CHANNEL_NAME = "fluxer_app/mesh"

        val SUPPORTED_METHODS =
            setOf(
                "initialize",
                "status",
                "register",
                "sendSignal",
                "pollSignals",
                "signContentBytes",
                "trustNode",
                "createGroup",
                "listGroups",
                "createGroupInvite",
                "acceptGroupInvite",
                "createMessage",
                "listMessages",
                "attachmentStatus",
                "getAttachmentData",
                "serveAttachmentChunk",
                "storeAttachmentChunk",
                "finishAttachmentDownload",
                "setAttachmentSeeding",
                "announceSeeder",
                "withdrawSeeder",
                "querySeeders",
                "announceSwarm",
                "withdrawSwarm",
                "querySwarm",
                "publishPending",
                "pullOrigin",
                "sync",
                "miniSync",
                "requeueOutbox",
                "retryInbox",
                "configureInbox",
                "registerInboxDevice",
                "listInboxDevices",
                "revokeInboxDevice",
                "hasOnlineInboxTarget",
                "sendInboxMessage",
                "pullInbox",
                "openInboxEnvelope",
                "ackInbox",
                "transferStats",
                "setTrafficVisibility",
            )
    }
}
