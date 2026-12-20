// SPDX-License-Identifier: AGPL-3.0-or-later

package dev.fluxer.mesh.sync

import dev.fluxer.mesh.SignedMeshEvent
import dev.fluxer.mesh.json.JsonValue
import java.security.PublicKey

class MeshStoreConflictException(message: String) : Exception(message)

enum class MeshIngestStatus {
	APPLIED,
	DUPLICATE,
	DEFERRED,
	IGNORED,
}

data class MeshIngestResult(
	val status: MeshIngestStatus,
	val messageId: String? = null,
)

data class MeshMessage(
	val eventId: String,
	val spaceId: String,
	val epoch: Long,
	val origin: String,
	val seq: Long,
	val authorUserId: String,
	val authorDeviceId: String,
	val content: String,
	val createdAt: String,
	val replyTo: String? = null,
	val editedAt: String? = null,
	val contentEventId: String = eventId,
	val deletedAt: String? = null,
	val deleteEventId: String? = null,
	val attachments: List<MeshAttachment> = emptyList(),
) {
	val isDeleted: Boolean get() = deletedAt != null
}

data class MeshGroup(
	val spaceId: String,
	val kind: String,
	val name: String,
	val adminUserId: String,
	val members: List<MeshGroupMember>,
)

data class MeshOutboxEntry(
	val event: SignedMeshEvent,
	val envelopeJson: String,
	val attempts: Int = 0,
	val nextAttemptAtMs: Long = 0L,
)

data class MeshInboxEntry(
	val event: SignedMeshEvent,
	val envelopeJson: String,
)

interface MeshLocalStore {
	fun putSpaceKey(spaceId: String, epoch: Long, groupKey: ByteArray)
	fun getSpaceKey(spaceId: String, epoch: Long): ByteArray?
	fun latestSpaceEpoch(spaceId: String): Long?

	fun putKnownNode(nodeId: String, publicKey: PublicKey)
	fun getKnownNodePublicKey(nodeId: String): PublicKey?
	fun listKnownNodeIds(): List<String>

	fun lastLocalEvent(origin: String): SignedMeshEvent?
	fun appendLocalEvent(event: SignedMeshEvent, content: JsonValue.Obj): MeshIngestResult
	fun listOutbox(limit: Int): List<MeshOutboxEntry>
	fun outboxSize(): Int
	fun recordOutboxFailure(eventId: String, attempts: Int, nextAttemptAtMs: Long)
	fun resetOutboxRetry(eventId: String): Boolean
	fun removeOutbox(eventId: String)

	fun putInboxEvent(event: SignedMeshEvent, envelopeJson: String)
	fun listInboxEvents(limit: Int): List<MeshInboxEntry>
	fun removeInboxEvent(eventId: String)
	fun inboxSize(): Int

	fun ingestRemoteEvent(event: SignedMeshEvent, content: JsonValue.Obj): MeshIngestResult
	fun getCursor(origin: String): Long
	fun setCursor(origin: String, seq: Long)

	fun getMessage(eventId: String): MeshMessage?
	fun listMessages(spaceId: String): List<MeshMessage>
	fun attachmentReceivedChunks(messageEventId: String, attachmentId: String): Int
	fun getAttachmentData(messageEventId: String, attachmentId: String): ByteArray?

	/**
	 * Content plane: attachment bytes never travel through the relay. They are stored
	 * locally per chunk and exchanged peer-to-peer. Returns false when the chunk does not
	 * match the signed descriptor of a known, non-deleted message.
	 */
	fun putAttachmentChunk(
		messageEventId: String,
		attachmentId: String,
		index: Int,
		data: ByteArray,
	): Boolean
	fun getAttachmentChunk(messageEventId: String, attachmentId: String, index: Int): ByteArray?
	fun clearAttachmentChunks(messageEventId: String, attachmentId: String)
	fun setAttachmentSeeding(messageEventId: String, attachmentId: String, seeding: Boolean)
	fun isAttachmentSeeding(messageEventId: String, attachmentId: String): Boolean
	fun getGroup(spaceId: String): MeshGroup?
	fun listGroups(): List<MeshGroup>
	fun listEvents(): List<SignedMeshEvent>

	fun close() {}
}
