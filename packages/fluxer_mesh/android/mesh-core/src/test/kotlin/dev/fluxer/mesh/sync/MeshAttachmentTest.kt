// SPDX-License-Identifier: AGPL-3.0-or-later

package dev.fluxer.mesh.sync

import dev.fluxer.mesh.MeshSigningIdentity
import dev.fluxer.mesh.SignedMeshEvent
import dev.fluxer.mesh.createMeshEvent
import dev.fluxer.mesh.createMeshEventId
import dev.fluxer.mesh.createMeshSpaceId
import dev.fluxer.mesh.generateMeshEncryptionIdentity
import dev.fluxer.mesh.generateMeshGroupKey
import dev.fluxer.mesh.generateMeshSigningIdentity
import dev.fluxer.mesh.json.JsonValue
import dev.fluxer.mesh.json.MeshJson
import dev.fluxer.mesh.relay.MeshRelayClient
import dev.fluxer.mesh.relay.MeshRelayResult
import dev.fluxer.mesh.sha256Hex
import dev.fluxer.mesh.signMeshBytes
import java.time.Instant

private const val ATTACHMENT_USER_ID = "100000000000000001"
private const val ATTACHMENT_REGISTRATION_SECRET = "test-secret"
private const val ATTACHMENT_BASE_TIME_MS = 1797537600000L

private class AttachmentHarness(
	val engine: MeshSyncEngine,
	val store: InMemoryMeshLocalStore,
	val identity: MeshSigningIdentity,
) {
	val nodeId: String get() = identity.nodeId
}

private fun attachmentCheck(condition: Boolean, message: String) {
	if (!condition) throw AssertionError(message)
}

private fun <T> MeshRelayResult<T>.attachmentOk(label: String): T =
	when (this) {
		is MeshRelayResult.Ok -> value
		is MeshRelayResult.Failed -> throw AssertionError("$label failed: ${error.message}")
	}

private fun attachmentTimestamp(ms: Long): String = Instant.ofEpochMilli(ms).toString()

fun main() {
	var now = ATTACHMENT_BASE_TIME_MS
	val clock: () -> Long = { now }
	val relay = InMemoryMeshRelay(clock, ATTACHMENT_REGISTRATION_SECRET)

	fun newNode(pageLimit: Int = 2): AttachmentHarness {
		val identity = generateMeshSigningIdentity()
		val encryptionIdentity = generateMeshEncryptionIdentity()
		val store = InMemoryMeshLocalStore()
		val client = MeshRelayClient(identity, relay, clock)
		val engine = MeshSyncEngine(
			identity = identity,
			userId = ATTACHMENT_USER_ID,
			store = store,
			relay = client,
			clock = clock,
			pageLimit = pageLimit,
			encryptionIdentity = encryptionIdentity,
		)
		return AttachmentHarness(engine, store, identity)
	}

	val nodeA = newNode()
	val nodeB = newNode()
	val nodeC = newNode()
	nodeA.engine.register(ATTACHMENT_REGISTRATION_SECRET).attachmentOk("register A")
	nodeB.engine.register(ATTACHMENT_REGISTRATION_SECRET).attachmentOk("register B")
	nodeC.engine.register(ATTACHMENT_REGISTRATION_SECRET).attachmentOk("register C")
	nodeA.engine.trustNode(nodeB.nodeId, nodeB.identity.publicKey)
	nodeB.engine.trustNode(nodeA.nodeId, nodeA.identity.publicKey)
	nodeC.engine.trustNode(nodeA.nodeId, nodeA.identity.publicKey)
	val spaceId = createMeshSpaceId()
	val groupKey = generateMeshGroupKey()
	nodeA.engine.addSpaceKey(spaceId, 0, groupKey)
	nodeB.engine.addSpaceKey(spaceId, 0, groupKey)
	nodeC.engine.addSpaceKey(spaceId, 0, groupKey)

	val plainContent = buildMessageCreateContent(
		author = MeshAuthor(ATTACHMENT_USER_ID, nodeA.nodeId),
		content = "sin adjuntos",
		createdAt = attachmentTimestamp(now),
	)
	attachmentCheck(
		!MeshJson.canonical(plainContent).contains("\"attachments\""),
		"Messages without attachments must preserve the existing wire shape",
	)

	val payload = ByteArray(300_000) { index -> (index * 31 + 7).toByte() }
	val outgoing = MeshOutgoingAttachment(
		filename = "foto.png",
		contentType = "image/png",
		data = payload,
		description = "una foto",
		placeholder = "iVBORw0KGgo=",
		width = 1920,
		height = 1080,
		durationMs = 1234L,
		waveform = "AAAA",
		flags = 1,
		chunkSize = 128 * 1024,
	)
	val messageEvent = nodeA.engine.createMessage(
		spaceId = spaceId,
		content = "con adjunto",
		attachments = listOf(outgoing),
	)
	val localMessage = nodeA.engine.getMessage(messageEvent.eventId)
	attachmentCheck(localMessage != null, "Local message must be projected")
	val localAttachment = localMessage!!.attachments.single()
	attachmentCheck(localAttachment.filename == "foto.png", "Attachment filename must round-trip")
	attachmentCheck(localAttachment.contentType == "image/png", "Attachment content type must round-trip")
	attachmentCheck(localAttachment.size == payload.size.toLong(), "Attachment size must match")
	attachmentCheck(localAttachment.sha256 == "sha256:${sha256Hex(payload)}", "Attachment hash must match")
	attachmentCheck(localAttachment.chunkSize == 128 * 1024, "Attachment chunk size must round-trip")
	attachmentCheck(localAttachment.chunkCount == 3, "Attachment chunk count must match")
	attachmentCheck(localAttachment.description == "una foto", "Attachment description must round-trip")
	attachmentCheck(localAttachment.placeholder == "iVBORw0KGgo=", "Attachment placeholder must round-trip")
	attachmentCheck(localAttachment.width == 1920 && localAttachment.height == 1080, "Attachment dimensions")
	attachmentCheck(localAttachment.durationMs == 1234L, "Attachment duration")
	attachmentCheck(localAttachment.waveform == "AAAA", "Attachment waveform")
	attachmentCheck(localAttachment.flags == 1, "Attachment flags")
	attachmentCheck(
		nodeA.engine.attachmentReceivedChunks(messageEvent.eventId, localAttachment.id) == 3,
		"All local chunks must be projected",
	)
	val localData = nodeA.engine.getAttachmentData(messageEvent.eventId, localAttachment.id)
	attachmentCheck(localData != null && localData.contentEquals(payload), "Local attachment data must match")

	val emptyAttachment = MeshOutgoingAttachment(
		filename = "vacio.bin",
		contentType = "application/octet-stream",
		data = ByteArray(0),
	)
	val emptyEvent = nodeA.engine.createMessage(
		spaceId = spaceId,
		content = "vacío",
		attachments = listOf(emptyAttachment),
	)
	val emptyMetadata = nodeA.engine.getMessage(emptyEvent.eventId)!!.attachments.single()
	attachmentCheck(emptyMetadata.chunkCount == 0 && emptyMetadata.size == 0L, "Empty attachment metadata")
	val emptyData = nodeA.engine.getAttachmentData(emptyEvent.eventId, emptyMetadata.id)
	attachmentCheck(emptyData != null && emptyData.isEmpty(), "Empty attachment must resolve to empty bytes")

	val published = nodeA.engine.publishPending()
	attachmentCheck(
		published.accepted == 5 && published.remaining == 0 && published.error == null,
		"Create and chunk events must publish",
	)
	val pulled = nodeB.engine.pullOrigin(nodeA.nodeId)
	attachmentCheck(
		pulled.applied == 5 && pulled.error == null && pulled.ignored == 0,
		"Remote node must apply create and every chunk",
	)
	val remoteMessage = nodeB.engine.getMessage(messageEvent.eventId)
	attachmentCheck(remoteMessage != null, "Remote message must be projected")
	val remoteAttachment = remoteMessage!!.attachments.single()
	attachmentCheck(remoteAttachment.id == localAttachment.id, "Remote attachment id must match")
	attachmentCheck(remoteAttachment.sha256 == localAttachment.sha256, "Remote attachment hash must match")
	attachmentCheck(
		nodeB.engine.attachmentReceivedChunks(messageEvent.eventId, remoteAttachment.id) == 3,
		"Remote chunks must all be received",
	)
	val remoteData = nodeB.engine.getAttachmentData(messageEvent.eventId, remoteAttachment.id)
	attachmentCheck(remoteData != null && remoteData.contentEquals(payload), "Remote attachment data must match")

	val miniPulled = nodeC.engine.pullOrigin(nodeA.nodeId, MeshSyncMode.MINI)
	attachmentCheck(
		miniPulled.error == null &&
			miniPulled.applied == 2 &&
			miniPulled.deferred == 3 &&
			miniPulled.cursor == 5L,
		"Mini sync must apply messages and defer attachment chunks",
	)
	val miniMessage = nodeC.engine.getMessage(messageEvent.eventId)
	attachmentCheck(
		miniMessage?.attachments?.singleOrNull()?.id == localAttachment.id,
		"Mini sync must project attachment metadata",
	)
	attachmentCheck(
		nodeC.engine.attachmentReceivedChunks(messageEvent.eventId, localAttachment.id) == 0,
		"Mini sync must not apply attachment chunks",
	)
	attachmentCheck(nodeC.store.inboxSize() == 3, "Mini sync must keep deferred chunks in inbox")
	val fullPulled = nodeC.engine.pullOrigin(nodeA.nodeId)
	attachmentCheck(
		fullPulled.error == null && fullPulled.applied == 0 && fullPulled.deferred == 0,
		"Full sync must drain deferred chunks without re-pulling events",
	)
	attachmentCheck(nodeC.store.inboxSize() == 0, "Full sync must drain the deferred inbox")
	attachmentCheck(
		nodeC.engine.attachmentReceivedChunks(messageEvent.eventId, localAttachment.id) == 3,
		"Full sync must apply deferred attachment chunks",
	)
	val miniData = nodeC.engine.getAttachmentData(messageEvent.eventId, localAttachment.id)
	attachmentCheck(miniData != null && miniData.contentEquals(payload), "Mini then full sync must match data")

	nodeA.engine.deleteMessage(messageEvent.eventId)
	attachmentCheck(
		nodeA.engine.getMessage(messageEvent.eventId)?.attachments?.isEmpty() == true,
		"Deleted message must hide attachment metadata",
	)
	attachmentCheck(
		nodeA.engine.getAttachmentData(messageEvent.eventId, localAttachment.id) == null,
		"Deleted message must clear local attachment data",
	)
	attachmentCheck(nodeA.engine.publishPending().accepted == 1, "Delete must publish")
	val deletePull = nodeB.engine.pullOrigin(nodeA.nodeId)
	attachmentCheck(deletePull.applied == 1 && deletePull.error == null, "Delete must replicate")
	attachmentCheck(
		nodeB.engine.getAttachmentData(messageEvent.eventId, remoteAttachment.id) == null,
		"Deleted message must clear remote attachment data",
	)

	val invalidCases = listOf<() -> Unit>(
		{
			nodeA.engine.createMessage(
				spaceId,
				"demasiados",
				attachments = List(MESH_ATTACHMENT_MAX_COUNT + 1) {
					MeshOutgoingAttachment("a.bin", "application/octet-stream", ByteArray(0))
				},
			)
		},
		{
			nodeA.engine.createMessage(
				spaceId,
				"chunk inválido",
				attachments = listOf(
					MeshOutgoingAttachment(
						"a.bin",
						"application/octet-stream",
						byteArrayOf(1),
						chunkSize = 0,
					),
				),
			)
		},
		{
			nodeA.engine.createMessage(
				spaceId,
				"nombre inválido",
				attachments = listOf(
					MeshOutgoingAttachment("mal\nnombre", "application/octet-stream", ByteArray(1)),
				),
			)
		},
	)
	for (runInvalid in invalidCases) {
		var rejected = false
		try {
			runInvalid()
		} catch (_: MeshContentException) {
			rejected = true
		}
		attachmentCheck(rejected, "Invalid outgoing attachment must be rejected")
	}

	val prepared = prepareMeshAttachments(
		listOf(
			MeshOutgoingAttachment("a.bin", "application/octet-stream", byteArrayOf(1, 2, 3)),
		),
	).single()
	val duplicateIdJson = JsonValue.Arr(listOf(meshAttachmentToJson(prepared), meshAttachmentToJson(prepared)))
	var duplicateRejected = false
	try {
		parseMeshAttachments(duplicateIdJson)
	} catch (_: MeshContentException) {
		duplicateRejected = true
	}
	attachmentCheck(duplicateRejected, "Duplicate attachment ids must be rejected")

	val tamperedStore = InMemoryMeshLocalStore()
	val identity = generateMeshSigningIdentity()
	val tamperSpaceId = createMeshSpaceId()
	val tamperKey = generateMeshGroupKey()
	val createdAt = attachmentTimestamp(now)
	var seq = 1L
	fun restore(content: JsonValue.Obj): SignedMeshEvent {
		val event = createMeshEvent(
			eventId = createMeshEventId(),
			origin = identity.nodeId,
			seq = seq++,
			spaceId = tamperSpaceId,
			epoch = 0,
			occurredAt = createdAt,
			prevHash = null,
			content = content,
			groupKey = tamperKey,
			sign = { bytes -> signMeshBytes(bytes, identity.privateKey) },
		)
		tamperedStore.restoreEvent(event, content)
		return event
	}
	val tamperMetadata = MeshAttachment(
		id = createMeshAttachmentId(),
		filename = "tamper.bin",
		contentType = "application/octet-stream",
		size = 5,
		sha256 = "sha256:${sha256Hex(byteArrayOf(1, 2, 3, 4, 5))}",
		chunkSize = 4,
		chunkCount = 2,
	)
	val tamperCreate = buildMessageCreateContent(
		author = MeshAuthor(ATTACHMENT_USER_ID, identity.nodeId),
		content = "tamper",
		createdAt = createdAt,
		attachments = listOf(tamperMetadata),
	)
	val tamperEvent = restore(tamperCreate)
	val badLength = buildAttachmentChunkContent(
		author = MeshAuthor(ATTACHMENT_USER_ID, identity.nodeId),
		attachmentId = tamperMetadata.id,
		messageEventId = tamperEvent.eventId,
		index = 0,
		data = byteArrayOf(1, 2, 3),
		createdAt = createdAt,
	)
	restore(badLength)
	attachmentCheck(
		tamperedStore.attachmentReceivedChunks(tamperEvent.eventId, tamperMetadata.id) == 0,
		"Chunk with wrong length must be ignored",
	)
	val badIndex = buildAttachmentChunkContent(
		author = MeshAuthor(ATTACHMENT_USER_ID, identity.nodeId),
		attachmentId = tamperMetadata.id,
		messageEventId = tamperEvent.eventId,
		index = 2,
		data = byteArrayOf(1, 2, 3, 4),
		createdAt = createdAt,
	)
	restore(badIndex)
	attachmentCheck(
		tamperedStore.attachmentReceivedChunks(tamperEvent.eventId, tamperMetadata.id) == 0,
		"Chunk with out-of-range index must be ignored",
	)
	val validSecond = buildAttachmentChunkContent(
		author = MeshAuthor(ATTACHMENT_USER_ID, identity.nodeId),
		attachmentId = tamperMetadata.id,
		messageEventId = tamperEvent.eventId,
		index = 1,
		data = byteArrayOf(5),
		createdAt = createdAt,
	)
	restore(validSecond)
	attachmentCheck(
		tamperedStore.getAttachmentData(tamperEvent.eventId, tamperMetadata.id) == null,
		"Incomplete attachment must not resolve",
	)
	val wrongFirst = buildAttachmentChunkContent(
		author = MeshAuthor(ATTACHMENT_USER_ID, identity.nodeId),
		attachmentId = tamperMetadata.id,
		messageEventId = tamperEvent.eventId,
		index = 0,
		data = byteArrayOf(9, 2, 3, 4),
		createdAt = createdAt,
	)
	restore(wrongFirst)
	attachmentCheck(
		tamperedStore.attachmentReceivedChunks(tamperEvent.eventId, tamperMetadata.id) == 2,
		"All chunks must be stored even if their hash is bad",
	)
	attachmentCheck(
		tamperedStore.getAttachmentData(tamperEvent.eventId, tamperMetadata.id) == null,
		"Hash mismatch must hide attachment bytes",
	)

	println("mesh attachments: all checks passed")
}
