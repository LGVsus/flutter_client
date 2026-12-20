// SPDX-License-Identifier: AGPL-3.0-or-later

package dev.fluxer.mesh.sync

/**
 * Content plane for mesh attachments.
 *
 * The relay only carries the signed `message.create` descriptor. The bytes are stored locally
 * and exchanged peer-to-peer through a [MeshContentTransport]. Downloading a file implies
 * seeding it; the user may stop seeding afterwards.
 */
data class MeshAttachmentRef(
	val messageEventId: String,
	val attachmentId: String,
)

interface MeshContentTransport {
	/**
	 * Number of distinct peers that claim to hold the complete file. No proof is required
	 * and peers are pseudonymous at the network level; only the number is exposed.
	 */
	fun countSeeders(ref: MeshAttachmentRef): Int

	/** Fetches one chunk from a peer that claims the complete file, or null if unavailable. */
	fun fetchChunk(ref: MeshAttachmentRef, index: Int): ByteArray?
}

enum class MeshAttachmentAvailability { NOT_DOWNLOADED, PARTIAL, COMPLETE }

data class MeshAttachmentContentStatus(
	val availability: MeshAttachmentAvailability,
	val receivedChunks: Int,
	val chunkCount: Int,
	val seeding: Boolean,
)

sealed class MeshDownloadResult {
	data object Complete : MeshDownloadResult()
	data object UnknownAttachment : MeshDownloadResult()
	data object NoTransport : MeshDownloadResult()
	data class Unavailable(val receivedChunks: Int) : MeshDownloadResult()
	data object Corrupt : MeshDownloadResult()
}

class MeshContentManager(
	private val store: MeshLocalStore,
	private val transport: MeshContentTransport? = null,
) {
	private fun descriptor(ref: MeshAttachmentRef): MeshAttachment? {
		val message = store.getMessage(ref.messageEventId) ?: return null
		if (message.isDeleted) return null
		return message.attachments.firstOrNull { it.id == ref.attachmentId }
	}

	fun status(ref: MeshAttachmentRef): MeshAttachmentContentStatus? {
		val attachment = descriptor(ref) ?: return null
		val received = store.attachmentReceivedChunks(ref.messageEventId, ref.attachmentId)
		val seeding = store.isAttachmentSeeding(ref.messageEventId, ref.attachmentId)
		// Chunks are only kept after the whole file passed SHA-256 verification (a failed
		// verification clears them), so a full set means a verified copy.
		val complete = if (attachment.chunkCount == 0) {
			store.getAttachmentData(ref.messageEventId, ref.attachmentId) != null
		} else {
			received == attachment.chunkCount
		}
		val availability = when {
			complete -> MeshAttachmentAvailability.COMPLETE
			received > 0 -> MeshAttachmentAvailability.PARTIAL
			else -> MeshAttachmentAvailability.NOT_DOWNLOADED
		}
		return MeshAttachmentContentStatus(availability, received, attachment.chunkCount, seeding)
	}

	/** Whether this node claims to hold the complete file (and therefore answers peers). */
	fun claimsComplete(ref: MeshAttachmentRef): Boolean =
		store.isAttachmentSeeding(ref.messageEventId, ref.attachmentId)

	/** Serves a chunk to a peer; only while seeding. */
	fun serveChunk(ref: MeshAttachmentRef, index: Int): ByteArray? {
		if (!claimsComplete(ref)) return null
		return store.getAttachmentChunk(ref.messageEventId, ref.attachmentId, index)
	}

	fun seederCount(ref: MeshAttachmentRef): Int? {
		if (descriptor(ref) == null) return null
		return transport?.countSeeders(ref)?.coerceAtLeast(0)
	}

	/**
	 * Stores one chunk received from a peer. Used by transports that drive the download
	 * themselves; returns false when the chunk does not match the signed descriptor.
	 */
	fun acceptChunk(ref: MeshAttachmentRef, index: Int, data: ByteArray): Boolean {
		if (descriptor(ref) == null) return false
		return store.putAttachmentChunk(ref.messageEventId, ref.attachmentId, index, data)
	}

	/**
	 * Verifies the SHA-256 of the whole file against the signed descriptor once every chunk is
	 * stored and, on success, starts seeding. A mismatch discards every chunk.
	 */
	fun finalizeDownload(ref: MeshAttachmentRef): MeshDownloadResult {
		val attachment = descriptor(ref) ?: return MeshDownloadResult.UnknownAttachment
		val received = store.attachmentReceivedChunks(ref.messageEventId, ref.attachmentId)
		if (received < attachment.chunkCount) return MeshDownloadResult.Unavailable(received)
		if (store.getAttachmentData(ref.messageEventId, ref.attachmentId) == null) {
			store.clearAttachmentChunks(ref.messageEventId, ref.attachmentId)
			return MeshDownloadResult.Corrupt
		}
		store.setAttachmentSeeding(ref.messageEventId, ref.attachmentId, true)
		return MeshDownloadResult.Complete
	}

	/**
	 * On-demand download. Resumes from chunks already stored, verifies the SHA-256 of the whole
	 * file against the signed descriptor and, on success, starts seeding (also when the user had
	 * stopped seeding a file that is already complete).
	 */
	fun download(
		ref: MeshAttachmentRef,
		onProgress: (received: Int, total: Int) -> Unit = { _, _ -> },
	): MeshDownloadResult {
		val attachment = descriptor(ref) ?: return MeshDownloadResult.UnknownAttachment
		if (claimsComplete(ref)) return MeshDownloadResult.Complete
		for (index in 0 until attachment.chunkCount) {
			if (store.getAttachmentChunk(ref.messageEventId, ref.attachmentId, index) != null) {
				continue
			}
			val activeTransport = transport ?: return MeshDownloadResult.NoTransport
			val data = activeTransport.fetchChunk(ref, index)
				?: return MeshDownloadResult.Unavailable(
					store.attachmentReceivedChunks(ref.messageEventId, ref.attachmentId),
				)
			if (!acceptChunk(ref, index, data)) {
				store.clearAttachmentChunks(ref.messageEventId, ref.attachmentId)
				return MeshDownloadResult.Corrupt
			}
			onProgress(
				store.attachmentReceivedChunks(ref.messageEventId, ref.attachmentId),
				attachment.chunkCount,
			)
		}
		return finalizeDownload(ref)
	}

	/** Voluntarily stops serving the file; the local copy is kept. */
	fun stopSeeding(ref: MeshAttachmentRef) {
		store.setAttachmentSeeding(ref.messageEventId, ref.attachmentId, false)
	}

	/** Resumes seeding, only if the complete, verified file is stored locally. */
	fun resumeSeeding(ref: MeshAttachmentRef): Boolean {
		if (descriptor(ref) == null) return false
		if (store.getAttachmentData(ref.messageEventId, ref.attachmentId) == null) return false
		store.setAttachmentSeeding(ref.messageEventId, ref.attachmentId, true)
		return true
	}
}
