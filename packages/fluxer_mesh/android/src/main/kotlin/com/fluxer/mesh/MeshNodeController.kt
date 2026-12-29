package com.fluxer.mesh

import android.content.Context
import dev.fluxer.mesh.MeshCryptoException
import dev.fluxer.mesh.MeshEncryptionIdentity
import dev.fluxer.mesh.MeshOpenedEnvelope
import dev.fluxer.mesh.MeshSigningIdentity
import dev.fluxer.mesh.MeshEventException
import dev.fluxer.mesh.deriveMeshEncryptionPublicKey
import dev.fluxer.mesh.deriveMeshNodeId
import dev.fluxer.mesh.exportMeshEncryptionPublicKey
import dev.fluxer.mesh.importMeshEncryptionPrivateKey
import dev.fluxer.mesh.importMeshEncryptionPublicKey
import dev.fluxer.mesh.importMeshSigningPrivateKey
import dev.fluxer.mesh.importMeshSigningPublicKey
import dev.fluxer.mesh.signMeshBytes
import dev.fluxer.mesh.json.JsonValue
import dev.fluxer.mesh.json.MeshJson
import dev.fluxer.mesh.relay.MeshRelayClient
import dev.fluxer.mesh.relay.MeshRelayError
import dev.fluxer.mesh.relay.MeshInboxClient
import dev.fluxer.mesh.relay.MeshInboxPullPage
import dev.fluxer.mesh.relay.MeshInboxRelayEntry
import dev.fluxer.mesh.relay.MESH_DEVICE_QUERY_MAX_USERS
import dev.fluxer.mesh.isValidMeshNodeId
import dev.fluxer.mesh.relay.MeshRelayResult
import dev.fluxer.mesh.sync.MeshLocalStore
import dev.fluxer.mesh.sync.MeshAttachment
import dev.fluxer.mesh.sync.MeshAttachmentRef
import dev.fluxer.mesh.sync.MeshDownloadResult
import dev.fluxer.mesh.sync.MeshGroup
import dev.fluxer.mesh.sync.MeshGroupMember
import dev.fluxer.mesh.sync.MeshInboxRetrySummary
import dev.fluxer.mesh.sync.MeshMessage
import dev.fluxer.mesh.sync.MeshOutgoingAttachment
import dev.fluxer.mesh.sync.MeshPublishSummary
import dev.fluxer.mesh.sync.MeshPullSummary
import dev.fluxer.mesh.sync.MeshSyncEngine
import dev.fluxer.mesh.sync.MeshSpaceTransferStats
import dev.fluxer.mesh.sync.MeshSyncError
import dev.fluxer.mesh.sync.MeshSyncSummary
import dev.fluxer.mesh.sync.MeshTransferStats
import dev.fluxer.mesh.sync.MeshUserTransferStats
import java.net.URI

class MeshCallException(
    val code: String,
    message: String,
) : Exception(message)

class MeshNodeController(
    context: Context,
) {
    private val appContext = context.applicationContext
    private val vault = MeshIdentityVault(appContext)
    private var userId: String? = null
    private var relayUrl: String? = null
    private var identity: MeshSigningIdentity? = null
    private var encryptionIdentity: MeshEncryptionIdentity? = null
    private var store: MeshLocalStore? = null
    @Volatile
    private var engine: MeshSyncEngine? = null
    private var inboxClient: MeshInboxClient? = null
    private var inboxToken: String? = null

    fun signContentBytes(bytes: ByteArray): String =
        signMeshBytes(bytes, requireIdentity().privateKey)

    fun initialize(
        requestedUserId: String,
        requestedRelayUrl: String,
    ): Map<String, Any?> {
        val normalizedUserId = requestedUserId.trim()
        if (normalizedUserId.isEmpty()) {
            throw MeshCallException("invalid_args", "user_id must not be blank")
        }
        val normalizedRelayUrl = normalizeRelayUrl(requestedRelayUrl)
        val currentEngine = engine
        if (
            currentEngine != null &&
            userId == normalizedUserId &&
            identity != null &&
            encryptionIdentity != null &&
            store != null
        ) {
            if (relayUrl != normalizedRelayUrl) {
                val newClient =
                    MeshRelayClient(
                        requireNotNull(identity),
                        HttpMeshRelayTransport(normalizedRelayUrl),
                    )
                engine =
                    MeshSyncEngine(
                        identity = requireNotNull(identity),
                        userId = normalizedUserId,
                        store = requireNotNull(store),
                        relay = newClient,
                        encryptionIdentity = requireNotNull(encryptionIdentity),
                    )
                relayUrl = normalizedRelayUrl
            }
            return identityMap(requireNotNull(identity), requireNotNull(encryptionIdentity))
        }

        inboxClient = null
        inboxToken = null
        val stored = vault.loadOrCreate(normalizedUserId)
        val signingPublicKey = importMeshSigningPublicKey(stored.signingPublicKey)
        if (deriveMeshNodeId(signingPublicKey) != stored.nodeId) {
            throw MeshCallException("identity_corrupt", "Stored signing identity is invalid")
        }
        val signingPrivateKey = importMeshSigningPrivateKey(stored.signingPrivateKey)
        val encryptionPublicKey = importMeshEncryptionPublicKey(stored.encryptionPublicKey)
        val encryptionPrivateKey = importMeshEncryptionPrivateKey(stored.encryptionPrivateKey)
        if (exportMeshEncryptionPublicKey(encryptionPublicKey) != stored.encryptionPublicKey) {
            throw MeshCallException("identity_corrupt", "Stored encryption identity is invalid")
        }
        if (
            exportMeshEncryptionPublicKey(deriveMeshEncryptionPublicKey(encryptionPrivateKey)) !=
            stored.encryptionPublicKey
        ) {
            throw MeshCallException("identity_corrupt", "Stored encryption identity does not match")
        }
        val signingIdentity =
            MeshSigningIdentity(
                nodeId = stored.nodeId,
                publicKey = signingPublicKey,
                privateKey = signingPrivateKey,
            )
        val encryption =
            MeshEncryptionIdentity(
                publicKey = encryptionPublicKey,
                privateKey = encryptionPrivateKey,
                publicKeyBase64Url = stored.encryptionPublicKey,
                privateKeyBase64Url = stored.encryptionPrivateKey,
            )
        val newStore = PersistentMeshLocalStore.open(appContext, normalizedUserId)
        val newEngine =
            MeshSyncEngine(
                identity = signingIdentity,
                userId = normalizedUserId,
                store = newStore,
                relay = MeshRelayClient(signingIdentity, HttpMeshRelayTransport(normalizedRelayUrl)),
                encryptionIdentity = encryption,
            )
        val previousStore = store
        userId = normalizedUserId
        relayUrl = normalizedRelayUrl
        identity = signingIdentity
        encryptionIdentity = encryption
        store = newStore
        engine = newEngine
        previousStore?.close()
        return identityMap(signingIdentity, encryption)
    }

    fun status(): Map<String, Any?> {
        val currentEngine = requireEngine()
        val currentStore = requireStore()
        return mapOf(
            "identity" to identityMap(requireIdentity(), requireEncryptionIdentity()),
            "outbox_size" to currentStore.outboxSize(),
            "inbox_size" to currentStore.inboxSize(),
            "group_count" to currentEngine.listGroups().size,
            "event_count" to currentStore.listEvents().size,
        )
    }

    fun register(registrationSecret: String): Map<String, Any?> {
        val registration = requireEngine().register(registrationSecret).requireRelayOk()
        return mapOf(
            "node_id" to registration.nodeId,
            "status" to registration.status,
            "created" to registration.created,
        )
    }

    /** Content plane: hands an opaque signaling payload to another node through the relay. */
    fun sendSignal(
        to: String,
        payload: String,
    ) {
        requireEngine().sendSignal(to, payload).requireRelayOk()
    }

    /** Content plane: returns and removes the signals waiting for this node. */
    fun pollSignals(
        limit: Int? = null,
        waitMs: Long? = null,
    ): List<Map<String, Any?>> =
        requireEngine()
            .pollSignals(limit = limit, waitMs = waitMs)
            .requireRelayOk()
            .map { signal ->
                mapOf(
                    "id" to signal.id,
                    "from" to signal.from,
                    "payload" to signal.payload,
                    "at" to signal.at,
                )
            }

    fun trustNode(
        nodeId: String,
        signingPublicKey: String,
    ) {
        val publicKey = importMeshSigningPublicKey(signingPublicKey)
        if (deriveMeshNodeId(publicKey) != nodeId) {
            throw MeshCallException("invalid_args", "node_id does not match signing_public_key")
        }
        requireEngine().trustNode(nodeId, publicKey)
    }

    fun createGroup(
        kind: String,
        name: String,
    ): Map<String, Any?> {
        val group = requireEngine().createGroup(kind = kind, name = name)
        return groupMap(group)
    }

    fun listGroups(): List<Map<String, Any?>> =
        requireEngine().listGroups().map(::groupMap)

    fun createGroupInvite(
        spaceId: String,
        recipientNodeId: String,
        recipientEncryptionPublicKey: String,
    ): String {
        val recipientPublicKey = importMeshEncryptionPublicKey(recipientEncryptionPublicKey)
        val invite =
            requireEngine().createGroupInvite(
                spaceId = spaceId,
                recipientNodeId = recipientNodeId,
                recipientPublicKey = recipientPublicKey,
            )
        return MeshJson.canonical(invite.toJson())
    }

    fun acceptGroupInvite(inviteJson: String) {
        requireEngine().acceptGroupInvite(inviteJson)
    }

    fun createMessage(
        spaceId: String,
        content: String,
        attachments: List<MeshOutgoingAttachment> = emptyList(),
    ): Map<String, Any?> {
        val currentEngine = requireEngine()
        val event =
            currentEngine.createMessage(
                spaceId = spaceId,
                content = content,
                attachments = attachments,
            )
        val message =
            currentEngine.getMessage(event.eventId)
                ?: throw MeshCallException("message_not_projected", "Message was not projected")
        return messageMap(message)
    }

    fun listMessages(spaceId: String): List<Map<String, Any?>> =
        requireEngine().listMessages(spaceId).map(::messageMap)

    fun attachmentStatus(
        messageEventId: String,
        attachmentId: String,
    ): Map<String, Any?> {
        val currentEngine = requireEngine()
        val message =
            currentEngine.getMessage(messageEventId)
                ?: throw MeshCallException("unknown_message", "Message $messageEventId is not known")
        val attachment =
            message.attachments.firstOrNull { it.id == attachmentId }
                ?: throw MeshCallException(
                    "unknown_attachment",
                    "Attachment $attachmentId is not part of message $messageEventId",
                )
        val content =
            currentEngine.contentManager().status(MeshAttachmentRef(messageEventId, attachmentId))
        return mapOf(
            "received_chunks" to
                currentEngine.attachmentReceivedChunks(messageEventId, attachmentId),
            "chunk_count" to attachment.chunkCount,
            "availability" to (content?.availability?.name?.lowercase() ?: "not_downloaded"),
            "seeding" to (content?.seeding ?: false),
        )
    }

    /** Content plane: serves one chunk to a peer; null unless this node is seeding the file. */
    fun serveAttachmentChunk(
        messageEventId: String,
        attachmentId: String,
        index: Int,
    ): ByteArray? =
        requireEngine()
            .contentManager()
            .serveChunk(MeshAttachmentRef(messageEventId, attachmentId), index)

    /** Content plane: stores a chunk received from a peer after validating it. */
    fun storeAttachmentChunk(
        messageEventId: String,
        attachmentId: String,
        index: Int,
        data: ByteArray,
    ): Boolean =
        requireEngine()
            .contentManager()
            .acceptChunk(MeshAttachmentRef(messageEventId, attachmentId), index, data)

    /** Content plane: verifies the SHA-256 of the downloaded file and starts seeding it. */
    fun finishAttachmentDownload(
        messageEventId: String,
        attachmentId: String,
    ): Map<String, Any?> {
        val currentEngine = requireEngine()
        val result =
            currentEngine
                .contentManager()
                .finalizeDownload(MeshAttachmentRef(messageEventId, attachmentId))
        return mapOf(
            "result" to
                when (result) {
                    MeshDownloadResult.Complete -> "complete"
                    MeshDownloadResult.Corrupt -> "corrupt"
                    MeshDownloadResult.UnknownAttachment -> "unknown_attachment"
                    MeshDownloadResult.NoTransport -> "no_transport"
                    is MeshDownloadResult.Unavailable -> "incomplete"
                },
            "received_chunks" to
                currentEngine.attachmentReceivedChunks(messageEventId, attachmentId),
        )
    }

    /**
     * Content plane: voluntary stop/resume of seeding. Resuming only works when the complete,
     * verified file is stored locally. Returns the resulting seeding state.
     */
    fun setAttachmentSeeding(
        messageEventId: String,
        attachmentId: String,
        seeding: Boolean,
    ): Boolean {
        val manager = requireEngine().contentManager()
        val ref = MeshAttachmentRef(messageEventId, attachmentId)
        if (seeding) {
            manager.resumeSeeding(ref)
        } else {
            manager.stopSeeding(ref)
        }
        return manager.claimsComplete(ref)
    }

    fun getAttachmentData(
        messageEventId: String,
        attachmentId: String,
    ): ByteArray? = requireEngine().getAttachmentData(messageEventId, attachmentId)

    fun announceSeeder(contentKey: String, descriptor: String) {
        requireEngine().announceSeeder(contentKey, descriptor).requireRelayOk()
    }

    fun withdrawSeeder(contentKey: String) {
        requireEngine().withdrawSeeder(contentKey).requireRelayOk()
    }

    fun querySeeders(contentKey: String): List<Map<String, Any?>> =
        requireEngine()
            .querySeeders(contentKey)
            .requireRelayOk()
            .map { seeder ->
                mapOf(
                    "node_id" to seeder.nodeId,
                    "descriptor" to seeder.descriptor,
                )
            }
    fun announceSwarm(
        contentKey: String,
        role: String,
        descriptor: String,
        bitfield: String? = null,
    ) {
        requireEngine().announceSwarm(contentKey, role, descriptor, bitfield).requireRelayOk()
    }

    fun withdrawSwarm(contentKey: String) {
        requireEngine().withdrawSwarm(contentKey).requireRelayOk()
    }

    fun querySwarm(contentKey: String): List<Map<String, Any?>> =
        requireEngine()
            .querySwarm(contentKey)
            .requireRelayOk()
            .map { peer ->
                mapOf(
                    "node_id" to peer.nodeId,
                    "role" to peer.role,
                    "bitfield" to peer.bitfield,
                    "descriptor" to peer.descriptor,
                )
            }

    fun publishPending(): Map<String, Any?> =
        publishSummaryMap(requireEngine().publishPending())

    fun pullOrigin(origin: String): Map<String, Any?> =
        pullSummaryMap(requireEngine().pullOrigin(origin))

    fun sync(origins: List<String>?): Map<String, Any?> =
        syncSummaryMap(requireEngine().sync(origins))

    fun miniSync(origins: List<String>?): Map<String, Any?> =
        syncSummaryMap(requireEngine().miniSync(origins))

    fun requeueOutbox(eventId: String): Boolean =
        requireEngine().requeueOutbox(eventId)

    fun retryInbox(limit: Int): Map<String, Any?> =
        inboxRetrySummaryMap(requireEngine().retryInbox(limit))

    fun transferStats(): Map<String, Any?> =
        transferStatsMap(requireEngine().transferStats())

    fun setTrafficVisibility(visible: Boolean): Int =
        requireEngine().setTrafficVisibility(visible).size

    fun configureInbox(
        apiBaseUrl: String,
        authToken: String,
    ) {
        val token = authToken.trim()
        if (token.isEmpty()) {
            throw MeshCallException("invalid_args", "auth_token must not be blank")
        }
        val normalizedBase = normalizeInboxBaseUrl(apiBaseUrl)
        inboxClient =
            MeshInboxClient(
                identity = requireIdentity(),
                encryptionIdentity = requireEncryptionIdentity(),
                transport = HttpMeshRelayTransport(normalizedBase),
                baseUrl = normalizedBase,
            )
        inboxToken = token
    }

    fun registerInboxDevice(): Map<String, Any?> {
        val registration =
            requireInboxClient().registerDevice(requireUserId(), requireInboxToken()).requireRelayOk()
        return deviceMap(registration.device) + ("created" to registration.created)
    }

    fun listOwnInboxDevices(): List<Map<String, Any?>> =
        requireInboxClient().listOwnDevices(requireInboxToken()).requireRelayOk().map(::deviceMap)

    fun revokeInboxDevice(nodeId: String): Boolean =
        requireInboxClient().revokeDevice(nodeId, requireInboxToken()).requireRelayOk()

    fun inboxTargetStatus(
        channelId: String,
        recipientUserIds: List<String>,
    ): Map<String, Boolean> {
        val userIds =
            recipientUserIds
                .map { it.trim() }
                .filter { it.isNotEmpty() }
                .distinct()
        if (userIds.isEmpty()) {
            return mapOf("any_target" to false, "online_target" to false)
        }
        val client = requireInboxClient()
        val token = requireInboxToken()
        val ownNodeId = requireIdentity().nodeId
        var anyTarget = false
        var onlineTarget = false
        for (offset in userIds.indices step MESH_DEVICE_QUERY_MAX_USERS) {
            val chunk =
                userIds.subList(
                    offset,
                    minOf(offset + MESH_DEVICE_QUERY_MAX_USERS, userIds.size),
                )
            val users = client.queryDevices(channelId, chunk, token).requireRelayOk()
            for (user in users) {
                for (device in user.devices) {
                    if (device.nodeId == ownNodeId) {
                        continue
                    }
                    if (!isValidMeshNodeId(device.nodeId)) {
                        continue
                    }
                    anyTarget = true
                    if (device.online) {
                        onlineTarget = true
                    }
                }
            }
        }
        return mapOf(
            "any_target" to anyTarget,
            "online_target" to onlineTarget,
        )
    }

    fun sendInboxMessage(
        spaceId: String,
        channelId: String,
        recipientUserIds: List<String>,
        kind: String,
        bodyJson: String,
        messageId: String?,
        ttlMs: Long?,
    ): Map<String, Any?> {
        val body =
            MeshJson.parse(bodyJson) as? JsonValue.Obj
                ?: throw MeshCallException("invalid_args", "body_json must be a JSON object")
        val result =
            requireInboxClient()
                .sendMessage(
                    spaceId = spaceId,
                    channelId = channelId,
                    recipientUserIds = recipientUserIds,
                    body = body,
                    authToken = requireInboxToken(),
                    kind = kind,
                    messageId = messageId,
                    ttlMs = ttlMs ?: dev.fluxer.mesh.MESH_INBOX_DEFAULT_TTL_MS,
                )
                .requireRelayOk()
        return mapOf(
            "message_id" to result.messageId,
            "target_count" to result.targetCount,
            "created_at" to result.createdAt,
            "expires_at" to result.expiresAt,
        )
    }

    fun pullInbox(limit: Int?): Map<String, Any?> {
        val page = requireInboxClient().pullInbox(limit).requireRelayOk()
        return inboxPullMap(page)
    }

    fun openInboxEnvelope(envelope: String): Map<String, Any?> {
        val opened =
            dev.fluxer.mesh.openMeshEnvelope(
                serialized = envelope,
                identity = requireIdentity(),
                encryptionIdentity = requireEncryptionIdentity(),
            )
        return openedEnvelopeMap(opened)
    }

    fun ackInbox(
        senderNodeId: String,
        messageId: String,
    ): Map<String, Any?> {
        val result =
            requireInboxClient().ackInbox(senderNodeId, messageId).requireRelayOk()
        return mapOf(
            "remaining" to result.remaining,
            "deleted" to result.deleted,
        )
    }

    fun close() {
        engine = null
        store?.close()
        store = null
        identity = null
        encryptionIdentity = null
        userId = null
        relayUrl = null
    }

    private fun deviceMap(device: dev.fluxer.mesh.relay.MeshRegisteredDevice): Map<String, Any?> =
        mapOf(
            "user_id" to device.userId,
            "node_id" to device.nodeId,
            "signing_public_key" to device.signingPublicKey,
            "encryption_public_key" to device.encryptionPublicKey,
            "created_at" to device.createdAt,
            "updated_at" to device.updatedAt,
        )

    private fun inboxEntryMap(entry: MeshInboxRelayEntry): Map<String, Any?> =
        mapOf(
            "message_id" to entry.messageId,
            "sender_node_id" to entry.senderNodeId,
            "space_id" to entry.spaceId,
            "envelope" to entry.envelope,
            "expires_at" to entry.expiresAt,
            "target_count" to entry.targetCount,
        )

    private fun inboxPullMap(page: MeshInboxPullPage): Map<String, Any?> =
        mapOf(
            "entries" to page.entries.map(::inboxEntryMap),
            "has_more" to page.hasMore,
        )

    private fun openedEnvelopeMap(opened: MeshOpenedEnvelope): Map<String, Any?> =
        mapOf(
            "message_id" to opened.envelope.messageId,
            "space_id" to opened.envelope.spaceId,
            "sender_node_id" to opened.envelope.senderNodeId,
            "kind" to opened.payload.kind,
            "body_json" to MeshJson.canonical(opened.payload.body),
            "created_at" to opened.envelope.createdAt,
            "expires_at" to opened.envelope.expiresAt,
        )

    private fun requireUserId(): String =
        userId ?: throw MeshCallException("not_initialized", "Mesh node is not initialized")

    private fun requireInboxClient(): MeshInboxClient =
        inboxClient
            ?: throw MeshCallException(
                "inbox_not_configured",
                "Mesh inbox session is not configured",
            )

    private fun requireInboxToken(): String =
        inboxToken
            ?: throw MeshCallException(
                "inbox_not_configured",
                "Mesh inbox token is not configured",
            )

    private fun normalizeInboxBaseUrl(value: String): String {
        val normalized = value.trim().trimEnd('/')
        val uri =
            try {
                URI(normalized)
            } catch (_: Exception) {
                throw MeshCallException("invalid_args", "api_base_url is not a valid URL")
            }
        if ((uri.scheme != "http" && uri.scheme != "https") || uri.host.isNullOrBlank()) {
            throw MeshCallException("invalid_args", "api_base_url must be an http(s) URL")
        }
        return normalized
    }

    private fun requireEngine(): MeshSyncEngine =
        engine ?: throw MeshCallException("not_initialized", "Call initialize before using mesh")

    private fun requireStore(): MeshLocalStore =
        store ?: throw MeshCallException("not_initialized", "Call initialize before using mesh")

    private fun requireIdentity(): MeshSigningIdentity =
        identity ?: throw MeshCallException("not_initialized", "Call initialize before using mesh")

    private fun requireEncryptionIdentity(): MeshEncryptionIdentity =
        encryptionIdentity
            ?: throw MeshCallException("not_initialized", "Call initialize before using mesh")

    private fun identityMap(
        signing: MeshSigningIdentity,
        encryption: MeshEncryptionIdentity,
    ): Map<String, Any?> =
        mapOf(
            "user_id" to requireNotNull(userId),
            "node_id" to signing.nodeId,
            "signing_public_key" to dev.fluxer.mesh.exportMeshSigningPublicKey(signing.publicKey),
            "encryption_public_key" to encryption.publicKeyBase64Url,
        )

    private fun groupMap(group: MeshGroup): Map<String, Any?> =
        mapOf(
            "space_id" to group.spaceId,
            "kind" to group.kind,
            "name" to group.name,
            "admin_user_id" to group.adminUserId,
            "members" to group.members.map(::memberMap),
        )

    private fun memberMap(member: MeshGroupMember): Map<String, Any?> =
        mapOf(
            "user_id" to member.userId,
            "device_id" to member.deviceId,
            "encryption_public_key" to member.encryptionPublicKey,
        )

    private fun messageMap(message: MeshMessage): Map<String, Any?> =
        mapOf(
            "event_id" to message.eventId,
            "space_id" to message.spaceId,
            "epoch" to message.epoch,
            "origin" to message.origin,
            "seq" to message.seq,
            "author_user_id" to message.authorUserId,
            "author_device_id" to message.authorDeviceId,
            "content" to message.content,
            "created_at" to message.createdAt,
            "reply_to" to message.replyTo,
            "edited_at" to message.editedAt,
            "content_event_id" to message.contentEventId,
            "deleted_at" to message.deletedAt,
            "delete_event_id" to message.deleteEventId,
            "attachments" to message.attachments.map(::attachmentMap),
        )

    private fun attachmentMap(attachment: MeshAttachment): Map<String, Any?> {
        val values = linkedMapOf<String, Any?>(
            "id" to attachment.id,
            "filename" to attachment.filename,
            "content_type" to attachment.contentType,
            "size" to attachment.size,
            "sha256" to attachment.sha256,
            "chunk_size" to attachment.chunkSize,
            "chunk_count" to attachment.chunkCount,
        )
        attachment.description?.let { values["description"] = it }
        attachment.placeholder?.let { values["placeholder"] = it }
        attachment.width?.let { values["width"] = it }
        attachment.height?.let { values["height"] = it }
        attachment.durationMs?.let { values["duration_ms"] = it }
        attachment.waveform?.let { values["waveform"] = it }
        if (attachment.flags != 0) values["flags"] = attachment.flags
        return values
    }

    private fun publishSummaryMap(summary: MeshPublishSummary): Map<String, Any?> =
        mapOf(
            "accepted" to summary.accepted,
            "duplicates" to summary.duplicates,
            "remaining" to summary.remaining,
            "error" to syncErrorMap(summary.error),
            "next_retry_at_ms" to summary.nextRetryAtMs,
            "exhausted" to summary.exhausted,
        )

    private fun pullSummaryMap(summary: MeshPullSummary): Map<String, Any?> =
        mapOf(
            "origin" to summary.origin,
            "applied" to summary.applied,
            "duplicates" to summary.duplicates,
            "deferred" to summary.deferred,
            "ignored" to summary.ignored,
            "skipped_unknown_space" to summary.skippedUnknownSpace,
            "cursor" to summary.cursor,
            "error" to syncErrorMap(summary.error),
        )

    private fun syncSummaryMap(summary: MeshSyncSummary): Map<String, Any?> =
        mapOf(
            "publish" to publishSummaryMap(summary.publish),
            "pulls" to summary.pulls.map(::pullSummaryMap),
        )

    private fun inboxRetrySummaryMap(summary: MeshInboxRetrySummary): Map<String, Any?> =
        mapOf(
            "attempts" to summary.attempts,
            "applied" to summary.applied,
            "duplicates" to summary.duplicates,
            "deferred" to summary.deferred,
            "ignored" to summary.ignored,
            "missing_key" to summary.missingKey,
            "failed" to summary.failed,
            "remaining" to summary.remaining,
        )

    private fun transferStatsMap(stats: MeshTransferStats): Map<String, Any?> =
        mapOf(
            "total_bytes" to stats.totalBytes,
            "total_events" to stats.totalEvents,
            "spaces" to stats.spaces.map(::spaceTransferMap),
            "users" to stats.users.map(::userTransferMap),
            "hidden_user_ids" to stats.hiddenUserIds,
        )

    private fun spaceTransferMap(stats: MeshSpaceTransferStats): Map<String, Any?> =
        mapOf(
            "space_id" to stats.spaceId,
            "kind" to stats.kind,
            "name" to stats.name,
            "total_bytes" to stats.totalBytes,
            "total_events" to stats.totalEvents,
            "users" to stats.users.map(::userTransferMap),
        )

    private fun userTransferMap(stats: MeshUserTransferStats): Map<String, Any?> =
        mapOf(
            "user_id" to stats.userId,
            "sent_bytes" to stats.sentBytes,
            "received_bytes" to stats.receivedBytes,
            "sent_events" to stats.sentEvents,
            "received_events" to stats.receivedEvents,
        )

    private fun syncErrorMap(error: MeshSyncError?): Map<String, Any?>? =
        when (error) {
            null -> null
            is MeshSyncError.Relay ->
                mapOf(
                    "type" to "relay",
                    "code" to relayErrorCode(error.error),
                    "message" to error.error.message,
                )
            is MeshSyncError.Protocol ->
                mapOf(
                    "type" to "protocol",
                    "code" to error.code,
                    "message" to (error.detail ?: error.code),
                )
        }

    private fun relayErrorCode(error: MeshRelayError): String =
        when (error) {
            is MeshRelayError.Rejected -> error.code
            is MeshRelayError.Unavailable -> "relay_unavailable"
        }

    private fun <T> MeshRelayResult<T>.requireRelayOk(): T =
        when (this) {
            is MeshRelayResult.Ok -> value
            is MeshRelayResult.Failed ->
                throw MeshCallException(relayErrorCode(error), error.message)
        }

    private fun normalizeRelayUrl(value: String): String {
        val normalized = value.trim().trimEnd('/')
        val uri =
            try {
                URI(normalized)
            } catch (_: Exception) {
                throw MeshCallException("invalid_args", "relay_url is not a valid URL")
            }
        if ((uri.scheme != "http" && uri.scheme != "https") || uri.host.isNullOrBlank()) {
            throw MeshCallException("invalid_args", "relay_url must be an http(s) URL")
        }
        return normalized
    }
}
