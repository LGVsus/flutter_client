// SPDX-License-Identifier: AGPL-3.0-or-later

package dev.fluxer.mesh.sync

import dev.fluxer.mesh.encodeBase64Url
import dev.fluxer.mesh.json.JsonValue
import dev.fluxer.mesh.json.MeshJson
import dev.fluxer.mesh.sha256Hex
import java.security.SecureRandom

const val MESH_ATTACHMENT_DEFAULT_CHUNK_BYTES = 256 * 1024
const val MESH_ATTACHMENT_MAX_BYTES = 16L * 1024 * 1024
const val MESH_ATTACHMENT_MAX_TOTAL_BYTES = 32L * 1024 * 1024
const val MESH_ATTACHMENT_MAX_COUNT = 10
const val MESH_ATTACHMENT_MAX_CHUNK_BYTES = 256 * 1024
const val MESH_ATTACHMENT_MAX_CHUNKS = 1024

private const val MESH_ATTACHMENT_MAX_FILENAME_LENGTH = 255
private const val MESH_ATTACHMENT_MAX_TEXT_LENGTH = 16_384
private const val MESH_ATTACHMENT_MAX_DURATION_MS = 7L * 24 * 60 * 60 * 1000
private const val MESH_ATTACHMENT_MAX_DIMENSION = 100_000

private val MESH_ATTACHMENT_ID_PATTERN = Regex("^att_[A-Za-z0-9_-]{16,64}$")
private val MESH_ATTACHMENT_HASH_PATTERN = Regex("^sha256:[0-9a-f]{64}$")
private val MESH_ATTACHMENT_CONTENT_TYPE_PATTERN = Regex(
	"^[A-Za-z0-9][A-Za-z0-9!#$&^_.+-]{0,63}/" +
		"[A-Za-z0-9][A-Za-z0-9!#$&^_.+-]{0,63}" +
		"(?:;[A-Za-z0-9!#$&^_.+=\\- ]{1,64}){0,8}$",
)

data class MeshAttachment(
	val id: String,
	val filename: String,
	val contentType: String,
	val size: Long,
	val sha256: String,
	val chunkSize: Int,
	val chunkCount: Int,
	val description: String? = null,
	val placeholder: String? = null,
	val width: Int? = null,
	val height: Int? = null,
	val durationMs: Long? = null,
	val waveform: String? = null,
	val flags: Int = 0,
)

data class MeshOutgoingAttachment(
	val filename: String,
	val contentType: String,
	val data: ByteArray,
	val description: String? = null,
	val placeholder: String? = null,
	val width: Int? = null,
	val height: Int? = null,
	val durationMs: Long? = null,
	val waveform: String? = null,
	val flags: Int = 0,
	val chunkSize: Int = MESH_ATTACHMENT_DEFAULT_CHUNK_BYTES,
)

fun createMeshAttachmentId(): String =
	"att_${encodeBase64Url(ByteArray(16).also { SecureRandom().nextBytes(it) })}"

fun isValidMeshAttachmentId(value: String): Boolean = MESH_ATTACHMENT_ID_PATTERN.matches(value)

private fun validateAttachmentFilename(value: String): String {
	if (value.isBlank() || value.length > MESH_ATTACHMENT_MAX_FILENAME_LENGTH) {
		throw MeshContentException("invalid_attachment", "attachment filename is invalid")
	}
	if (value.any { it.code < 0x20 || it.code == 0x7f }) {
		throw MeshContentException("invalid_attachment", "attachment filename contains control characters")
	}
	return value
}

private fun validateAttachmentContentType(value: String): String {
	if (!MESH_ATTACHMENT_CONTENT_TYPE_PATTERN.matches(value)) {
		throw MeshContentException("invalid_attachment", "attachment content_type is invalid")
	}
	return value
}

private fun validateOptionalText(value: String?, field: String): String? {
	if (value == null) return null
	if (value.length > MESH_ATTACHMENT_MAX_TEXT_LENGTH) {
		throw MeshContentException("invalid_attachment", "$field is too long")
	}
	return value
}

private fun validateOptionalDimension(value: Int?, field: String): Int? {
	if (value == null) return null
	if (value <= 0 || value > MESH_ATTACHMENT_MAX_DIMENSION) {
		throw MeshContentException("invalid_attachment", "$field is out of range")
	}
	return value
}

private fun validateOptionalDuration(value: Long?): Long? {
	if (value == null) return null
	if (value < 0 || value > MESH_ATTACHMENT_MAX_DURATION_MS) {
		throw MeshContentException("invalid_attachment", "duration_ms is out of range")
	}
	return value
}

private fun validateOptionalFlags(value: Int): Int {
	if (value < 0) {
		throw MeshContentException("invalid_attachment", "flags must be non-negative")
	}
	return value
}

private fun expectedAttachmentChunkCount(size: Long, chunkSize: Int): Long =
	if (size == 0L) 0L else (size + chunkSize - 1) / chunkSize

fun validateMeshAttachment(attachment: MeshAttachment): MeshAttachment {
	if (!isValidMeshAttachmentId(attachment.id)) {
		throw MeshContentException("invalid_attachment", "attachment id is invalid")
	}
	validateAttachmentFilename(attachment.filename)
	validateAttachmentContentType(attachment.contentType)
	if (attachment.size < 0 || attachment.size > MESH_ATTACHMENT_MAX_BYTES) {
		throw MeshContentException("invalid_attachment", "attachment size is out of range")
	}
	if (attachment.chunkSize !in 1..MESH_ATTACHMENT_MAX_CHUNK_BYTES) {
		throw MeshContentException("invalid_attachment", "attachment chunk_size is out of range")
	}
	val expectedCount = expectedAttachmentChunkCount(attachment.size, attachment.chunkSize)
	if (expectedCount > MESH_ATTACHMENT_MAX_CHUNKS) {
		throw MeshContentException("invalid_attachment", "attachment has too many chunks")
	}
	if (attachment.chunkCount.toLong() != expectedCount) {
		throw MeshContentException("invalid_attachment", "attachment chunk_count does not match its size")
	}
	if (!MESH_ATTACHMENT_HASH_PATTERN.matches(attachment.sha256)) {
		throw MeshContentException("invalid_attachment", "attachment sha256 is invalid")
	}
	validateOptionalText(attachment.description, "description")
	validateOptionalText(attachment.placeholder, "placeholder")
	validateOptionalText(attachment.waveform, "waveform")
	validateOptionalDimension(attachment.width, "width")
	validateOptionalDimension(attachment.height, "height")
	validateOptionalDuration(attachment.durationMs)
	validateOptionalFlags(attachment.flags)
	return attachment
}

fun meshAttachmentToJson(attachment: MeshAttachment): JsonValue.Obj {
	validateMeshAttachment(attachment)
	val fields = mutableListOf<Pair<String, JsonValue>>(
		"id" to MeshJson.str(attachment.id),
		"filename" to MeshJson.str(attachment.filename),
		"content_type" to MeshJson.str(attachment.contentType),
		"size" to MeshJson.num(attachment.size),
		"sha256" to MeshJson.str(attachment.sha256),
		"chunk_size" to MeshJson.num(attachment.chunkSize.toLong()),
		"chunk_count" to MeshJson.num(attachment.chunkCount.toLong()),
	)
	attachment.description?.let { fields += "description" to MeshJson.str(it) }
	attachment.placeholder?.let { fields += "placeholder" to MeshJson.str(it) }
	attachment.width?.let { fields += "width" to MeshJson.num(it.toLong()) }
	attachment.height?.let { fields += "height" to MeshJson.num(it.toLong()) }
	attachment.durationMs?.let { fields += "duration_ms" to MeshJson.num(it) }
	attachment.waveform?.let { fields += "waveform" to MeshJson.str(it) }
	if (attachment.flags != 0) fields += "flags" to MeshJson.num(attachment.flags.toLong())
	return MeshJson.obj(*fields.toTypedArray())
}

private fun parseOptionalText(value: JsonValue?, field: String): String? =
	when (value) {
		null, JsonValue.Null -> null
		is JsonValue.Str -> validateOptionalText(value.value, field)
		else -> throw MeshContentException("invalid_attachment", "$field must be a string")
	}

private fun parseOptionalInt(value: JsonValue?, field: String): Int? =
	when (value) {
		null, JsonValue.Null -> null
		is JsonValue.Num -> {
			if (value.value < Int.MIN_VALUE || value.value > Int.MAX_VALUE) {
				throw MeshContentException("invalid_attachment", "$field is out of range")
			}
			value.value.toInt()
		}
		else -> throw MeshContentException("invalid_attachment", "$field must be an integer")
	}

private fun parseOptionalLong(value: JsonValue?, field: String): Long? =
	when (value) {
		null, JsonValue.Null -> null
		is JsonValue.Num -> value.value
		else -> throw MeshContentException("invalid_attachment", "$field must be an integer")
	}

fun parseMeshAttachment(value: JsonValue?): MeshAttachment {
	val attachment = value as? JsonValue.Obj
		?: throw MeshContentException("invalid_attachment", "attachment must be an object")
	val id = (attachment.values["id"] as? JsonValue.Str)?.value
		?: throw MeshContentException("invalid_attachment", "attachment id is missing")
	val filename = (attachment.values["filename"] as? JsonValue.Str)?.value
		?: throw MeshContentException("invalid_attachment", "attachment filename is missing")
	val contentType = (attachment.values["content_type"] as? JsonValue.Str)?.value
		?: throw MeshContentException("invalid_attachment", "attachment content_type is missing")
	val size = (attachment.values["size"] as? JsonValue.Num)?.value
		?: throw MeshContentException("invalid_attachment", "attachment size is missing")
	val sha256 = (attachment.values["sha256"] as? JsonValue.Str)?.value
		?: throw MeshContentException("invalid_attachment", "attachment sha256 is missing")
	val chunkSize = (attachment.values["chunk_size"] as? JsonValue.Num)?.value
		?: throw MeshContentException("invalid_attachment", "attachment chunk_size is missing")
	val chunkCount = (attachment.values["chunk_count"] as? JsonValue.Num)?.value
		?: throw MeshContentException("invalid_attachment", "attachment chunk_count is missing")
	if (chunkSize < Int.MIN_VALUE || chunkSize > Int.MAX_VALUE) {
		throw MeshContentException("invalid_attachment", "attachment chunk_size is out of range")
	}
	if (chunkCount < 0 || chunkCount > Int.MAX_VALUE) {
		throw MeshContentException("invalid_attachment", "attachment chunk_count is out of range")
	}
	val flags = parseOptionalInt(attachment.values["flags"], "flags") ?: 0
	val parsed = MeshAttachment(
		id = id,
		filename = filename,
		contentType = contentType,
		size = size,
		sha256 = sha256,
		chunkSize = chunkSize.toInt(),
		chunkCount = chunkCount.toInt(),
		description = parseOptionalText(attachment.values["description"], "description"),
		placeholder = parseOptionalText(attachment.values["placeholder"], "placeholder"),
		width = parseOptionalInt(attachment.values["width"], "width"),
		height = parseOptionalInt(attachment.values["height"], "height"),
		durationMs = parseOptionalLong(attachment.values["duration_ms"], "duration_ms"),
		waveform = parseOptionalText(attachment.values["waveform"], "waveform"),
		flags = flags,
	)
	return validateMeshAttachment(parsed)
}

fun parseMeshAttachments(value: JsonValue?): List<MeshAttachment> {
	val raw = when (value) {
		null, JsonValue.Null -> return emptyList()
		is JsonValue.Arr -> value.values
		else -> throw MeshContentException("invalid_attachment", "attachments must be an array")
	}
	if (raw.size > MESH_ATTACHMENT_MAX_COUNT) {
		throw MeshContentException("invalid_attachment", "too many attachments")
	}
	val attachments = raw.map(::parseMeshAttachment)
	if (attachments.map { it.id }.toSet().size != attachments.size) {
		throw MeshContentException("invalid_attachment", "attachment ids must be unique")
	}
	var totalBytes = 0L
	for (attachment in attachments) {
		totalBytes += attachment.size
		if (totalBytes > MESH_ATTACHMENT_MAX_TOTAL_BYTES) {
			throw MeshContentException("invalid_attachment", "attachments are too large")
		}
	}
	return attachments
}

fun prepareMeshAttachments(attachments: List<MeshOutgoingAttachment>): List<MeshAttachment> {
	if (attachments.size > MESH_ATTACHMENT_MAX_COUNT) {
		throw MeshContentException("invalid_attachment", "too many attachments")
	}
	var totalBytes = 0L
	return attachments.map { draft ->
		if (draft.data.size.toLong() > MESH_ATTACHMENT_MAX_BYTES) {
			throw MeshContentException("invalid_attachment", "attachment is too large")
		}
		totalBytes += draft.data.size
		if (totalBytes > MESH_ATTACHMENT_MAX_TOTAL_BYTES) {
			throw MeshContentException("invalid_attachment", "attachments are too large")
		}
		if (draft.chunkSize !in 1..MESH_ATTACHMENT_MAX_CHUNK_BYTES) {
			throw MeshContentException("invalid_attachment", "attachment chunk_size is out of range")
		}
		validateMeshAttachment(
			MeshAttachment(
				id = createMeshAttachmentId(),
				filename = draft.filename,
				contentType = draft.contentType,
				size = draft.data.size.toLong(),
				sha256 = "sha256:${sha256Hex(draft.data)}",
				chunkSize = draft.chunkSize,
				chunkCount = expectedAttachmentChunkCount(
					draft.data.size.toLong(),
					draft.chunkSize,
				).toInt(),
				description = draft.description,
				placeholder = draft.placeholder,
				width = draft.width,
				height = draft.height,
				durationMs = draft.durationMs,
				waveform = draft.waveform,
				flags = draft.flags,
			),
		)
	}
}
