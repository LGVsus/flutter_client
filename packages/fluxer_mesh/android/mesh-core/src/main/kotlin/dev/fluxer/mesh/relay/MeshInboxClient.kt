// SPDX-License-Identifier: AGPL-3.0-or-later

package dev.fluxer.mesh.relay

import dev.fluxer.mesh.MESH_INBOX_DEFAULT_TTL_MS
import dev.fluxer.mesh.MESH_INBOX_MAX_TARGETS
import dev.fluxer.mesh.MeshEncryptionIdentity
import dev.fluxer.mesh.MeshSigningIdentity
import dev.fluxer.mesh.MeshSealedTarget
import dev.fluxer.mesh.exportMeshEncryptionPublicKey
import dev.fluxer.mesh.exportMeshSigningPublicKey
import dev.fluxer.mesh.isValidMeshNodeId
import dev.fluxer.mesh.json.JsonParseException
import dev.fluxer.mesh.json.JsonValue
import dev.fluxer.mesh.json.MeshJson
import dev.fluxer.mesh.openMeshEnvelope
import dev.fluxer.mesh.sealMeshEnvelope
import dev.fluxer.mesh.signMeshBytes
import dev.fluxer.mesh.signRelayRequest
import java.net.URI
import java.net.URLEncoder
import java.time.Instant
import java.time.format.DateTimeFormatterBuilder
import java.util.UUID

const val MESH_DEVICE_REGISTRATION_CONTEXT = "fluxer-mesh-device-registration-v1"
const val MESH_DEVICE_QUERY_MAX_USERS = 32
const val MESH_INBOX_DEFAULT_PULL_LIMIT = 100
private const val MESH_INBOX_MAX_PULL_PAGES = 20
private val MESH_INBOX_TIMESTAMP_FORMATTER = DateTimeFormatterBuilder().appendInstant(3).toFormatter()
private val MESH_INBOX_MESSAGE_ID_PATTERN = Regex("^[A-Za-z0-9_-]{1,128}$")

interface MeshHttpTransport {
	fun request(
		method: String,
		url: String,
		headers: Map<String, String>,
		body: String?,
	): MeshRelayTransportResult
}

data class MeshRegisteredDevice(
	val userId: String,
	val nodeId: String,
	val signingPublicKey: String,
	val encryptionPublicKey: String,
	val createdAt: String,
	val updatedAt: String,
	val online: Boolean = true,
)

data class MeshDeviceQueryUser(
	val userId: String,
	val devices: List<MeshRegisteredDevice>,
)

data class MeshDeviceRegistrationResult(
	val device: MeshRegisteredDevice,
	val created: Boolean,
)

data class MeshInboxRelayEntry(
	val messageId: String,
	val senderNodeId: String,
	val spaceId: String,
	val envelope: String,
	val expiresAt: String,
	val targetCount: Int,
)

data class MeshInboxPullPage(
	val entries: List<MeshInboxRelayEntry>,
	val hasMore: Boolean,
)

data class MeshInboxEnqueueResult(
	val duplicate: Boolean,
	val targetCount: Int,
	val expiresAt: String,
)

data class MeshInboxAckResult(
	val remaining: Int,
	val deleted: Boolean,
)

data class MeshInboxSendResult(
	val messageId: String,
	val targetCount: Int,
	val createdAt: String,
	val expiresAt: String,
)

data class MeshOpenedInboxEntry(
	val entry: MeshInboxRelayEntry,
	val kind: String,
	val body: JsonValue.Obj,
	val createdAt: String,
	val expiresAt: String,
)

class MeshInboxClient(
	private val identity: MeshSigningIdentity,
	private val encryptionIdentity: MeshEncryptionIdentity,
	private val transport: MeshHttpTransport,
	baseUrl: String,
	private val clock: () -> Long = { System.currentTimeMillis() },
) {
	private val baseUrl = normalizeInboxBaseUrl(baseUrl)

	fun registerDevice(
		userId: String,
		authToken: String,
	): MeshRelayResult<MeshDeviceRegistrationResult> {
		require(userId.isNotBlank()) { "userId must not be blank" }
		require(authToken.isNotBlank()) { "authToken must not be blank" }
		val timestamp = clock().toString()
		val signingPublicKey = exportMeshSigningPublicKey(identity.publicKey)
		val encryptionPublicKey = exportMeshEncryptionPublicKey(encryptionIdentity.publicKey)
		val proof = signMeshBytes(
			buildMeshDeviceRegistrationSigningBytes(
				userId = userId,
				timestamp = timestamp,
				nodeId = identity.nodeId,
				signingPublicKey = signingPublicKey,
				encryptionPublicKey = encryptionPublicKey,
			),
			identity.privateKey,
		)
		val body = MeshJson.canonical(
			MeshJson.obj(
				"node_id" to MeshJson.str(identity.nodeId),
				"signing_public_key" to MeshJson.str(signingPublicKey),
				"encryption_public_key" to MeshJson.str(encryptionPublicKey),
				"timestamp" to MeshJson.str(timestamp),
				"proof" to MeshJson.str(proof),
			),
		)
		val response = request(
			method = "POST",
			url = "$baseUrl/relay/v2/devices",
			headers = authenticatedHeaders(authToken, withJsonBody = true),
			body = body,
		)
		return execute(response) { payload ->
			MeshDeviceRegistrationResult(
				device = parseDevice(payload.values["device"]),
				created = requiredBool(payload, "created"),
			)
		}
	}

	fun listOwnDevices(authToken: String): MeshRelayResult<List<MeshRegisteredDevice>> {
		val response = request(
			method = "GET",
			url = "$baseUrl/relay/v2/devices",
			headers = authenticatedHeaders(authToken, withJsonBody = false),
			body = null,
		)
		return execute(response) { payload ->
			requiredArray(payload, "devices").values.map(::parseDevice)
		}
	}

	fun queryDevices(
		channelId: String,
		userIds: List<String>,
		authToken: String,
	): MeshRelayResult<List<MeshDeviceQueryUser>> {
		if (userIds.isEmpty() || userIds.size > MESH_DEVICE_QUERY_MAX_USERS) {
			throw IllegalArgumentException("user_ids must contain between 1 and $MESH_DEVICE_QUERY_MAX_USERS users")
		}
		val body = MeshJson.canonical(
			MeshJson.obj(
				"channel_id" to MeshJson.str(channelId),
				"user_ids" to JsonValue.Arr(userIds.map { MeshJson.str(it) }),
			),
		)
		val response = request(
			method = "POST",
			url = "$baseUrl/relay/v2/devices/query",
			headers = authenticatedHeaders(authToken, withJsonBody = true),
			body = body,
		)
		return execute(response) { payload ->
			requiredArray(payload, "users").values.map { value ->
				val user = value as? JsonValue.Obj
					?: throw JsonParseException("Device query user must be an object")
				MeshDeviceQueryUser(
					userId = requiredString(user, "user_id"),
					devices = requiredArray(user, "devices").values.map(::parseDevice),
				)
			}
		}
	}

	fun revokeDevice(
		nodeId: String,
		authToken: String,
	): MeshRelayResult<Boolean> {
		if (!isValidMeshNodeId(nodeId)) {
			throw IllegalArgumentException("nodeId is invalid")
		}
		val encoded = URLEncoder.encode(nodeId, Charsets.UTF_8.name())
		val response = request(
			method = "DELETE",
			url = "$baseUrl/relay/v2/devices/$encoded",
			headers = authenticatedHeaders(authToken, withJsonBody = false),
			body = null,
		)
		return execute(response) { payload -> requiredBool(payload, "revoked") }
	}

	fun enqueue(
		messageId: String,
		spaceId: String,
		targetDevices: List<String>,
		envelope: String,
	): MeshRelayResult<MeshInboxEnqueueResult> {
		val body = MeshJson.canonical(
			MeshJson.obj(
				"message_id" to MeshJson.str(messageId),
				"space_id" to MeshJson.str(spaceId),
				"target_devices" to JsonValue.Arr(targetDevices.map { MeshJson.str(it) }),
				"envelope" to MeshJson.str(envelope),
			),
		)
		val response = signedPost("/relay/v2/inbox/enqueue", body)
		return execute(response) { payload ->
			MeshInboxEnqueueResult(
				duplicate = requiredBool(payload, "duplicate"),
				targetCount = requiredLong(payload, "target_count").toInt(),
				expiresAt = requiredString(payload, "expires_at"),
			)
		}
	}

	fun pullInbox(limit: Int? = null): MeshRelayResult<MeshInboxPullPage> {
		if (limit != null && limit <= 0) {
			throw IllegalArgumentException("limit must be positive")
		}
		val body = if (limit == null) {
			"{}"
		} else {
			MeshJson.canonical(MeshJson.obj("limit" to MeshJson.num(limit.toLong())))
		}
		val response = signedPost("/relay/v2/inbox/pull", body)
		return execute(response) { payload ->
			MeshInboxPullPage(
				entries = requiredArray(payload, "entries").values.map(::parseInboxEntry),
				hasMore = requiredBool(payload, "has_more"),
			)
		}
	}

	fun ackInbox(
		senderNodeId: String,
		messageId: String,
	): MeshRelayResult<MeshInboxAckResult> {
		val body = MeshJson.canonical(
			MeshJson.obj(
				"sender_node_id" to MeshJson.str(senderNodeId),
				"message_id" to MeshJson.str(messageId),
			),
		)
		val response = signedPost("/relay/v2/inbox/ack", body)
		return execute(response) { payload ->
			MeshInboxAckResult(
				remaining = requiredLong(payload, "remaining").toInt(),
				deleted = requiredBool(payload, "deleted"),
			)
		}
	}

	fun sendMessage(
		spaceId: String,
		channelId: String,
		recipientUserIds: List<String>,
		body: JsonValue.Obj,
		authToken: String,
		kind: String = "message",
		messageId: String? = null,
		ttlMs: Long = MESH_INBOX_DEFAULT_TTL_MS,
		includeSenderNode: Boolean = false,
		allowOfflineTargets: Boolean = false,
	): MeshRelayResult<MeshInboxSendResult> {
		require(spaceId.isNotBlank()) { "spaceId must not be blank" }
		require(recipientUserIds.isNotEmpty()) { "recipientUserIds must not be empty" }
		require(ttlMs > 0) { "ttlMs must be positive" }
		val resolvedMessageId = messageId ?: "msg_${UUID.randomUUID().toString().replace("-", "")}"
		if (!MESH_INBOX_MESSAGE_ID_PATTERN.matches(resolvedMessageId)) {
			throw IllegalArgumentException("messageId is invalid")
		}
		val targetsByNode = linkedMapOf<String, MeshSealedTarget>()
		var hasOnlineTarget = false
		val uniqueRecipients = recipientUserIds.distinct()
		for (offset in uniqueRecipients.indices step MESH_DEVICE_QUERY_MAX_USERS) {
			val chunk = uniqueRecipients.subList(
				offset,
				minOf(offset + MESH_DEVICE_QUERY_MAX_USERS, uniqueRecipients.size),
			)
			val queried = when (val result = queryDevices(channelId, chunk, authToken)) {
				is MeshRelayResult.Ok -> result.value
				is MeshRelayResult.Failed -> return MeshRelayResult.Failed(result.error)
			}
			for (user in queried) {
				for (device in user.devices) {
					val isOwnNode = device.nodeId == identity.nodeId
					if (isOwnNode && !includeSenderNode) continue
					if (!isValidMeshNodeId(device.nodeId)) continue
					if (!isOwnNode && device.online) hasOnlineTarget = true
					targetsByNode[device.nodeId] = MeshSealedTarget(
						nodeId = device.nodeId,
						encryptionPublicKey = device.encryptionPublicKey,
					)
				}
			}
		}
		if (targetsByNode.isEmpty() || (!allowOfflineTargets && !hasOnlineTarget)) {
			return MeshRelayResult.Failed(
				MeshRelayError.Rejected(409, "no_target_devices"),
			)
		}
		if (targetsByNode.size > MESH_INBOX_MAX_TARGETS) {
			return MeshRelayResult.Failed(
				MeshRelayError.Rejected(400, "too_many_target_devices"),
			)
		}
		val createdAtMs = clock()
		val expiresAtMs = createdAtMs + ttlMs
		val envelope = sealMeshEnvelope(
			identity = identity,
			messageId = resolvedMessageId,
			spaceId = spaceId,
			targets = targetsByNode.values.toList(),
			body = body,
			kind = kind,
			createdAtMs = createdAtMs,
			expiresAtMs = expiresAtMs,
		)
		val queued = when (
			val result = enqueue(
				messageId = resolvedMessageId,
				spaceId = spaceId,
				targetDevices = targetsByNode.keys.toList(),
				envelope = envelope,
			)
		) {
			is MeshRelayResult.Ok -> result.value
			is MeshRelayResult.Failed -> return MeshRelayResult.Failed(result.error)
		}
		return MeshRelayResult.Ok(
			MeshInboxSendResult(
				messageId = resolvedMessageId,
				targetCount = queued.targetCount,
				createdAt = formatInboxTimestamp(createdAtMs),
				expiresAt = queued.expiresAt.ifBlank { formatInboxTimestamp(expiresAtMs) },
			),
		)
	}

	fun openEntry(
		entry: MeshInboxRelayEntry,
		nowMs: Long = clock(),
	): MeshOpenedInboxEntry {
		val opened = openMeshEnvelope(
			serialized = entry.envelope,
			identity = identity,
			encryptionIdentity = encryptionIdentity,
			nowMs = nowMs,
		)
		if (
			opened.envelope.senderNodeId != entry.senderNodeId ||
			opened.envelope.messageId != entry.messageId ||
			opened.envelope.spaceId != entry.spaceId
		) {
			throw IllegalArgumentException("Inbox metadata does not match encrypted envelope")
		}
		return MeshOpenedInboxEntry(
			entry = entry,
			kind = opened.payload.kind,
			body = opened.payload.body,
			createdAt = opened.envelope.createdAt,
			expiresAt = opened.envelope.expiresAt,
		)
	}

	private fun signedPost(path: String, body: String): MeshRelayTransportResult {
		val url = "$baseUrl$path"
		val signingPath = externallyVisiblePath(url)
		val signed = signRelayRequest(
			identity = identity,
			method = "POST",
			path = signingPath,
			body = body,
			timestampMs = clock(),
		)
		return request(
			method = "POST",
			url = url,
			headers = mapOf(
				"content-type" to "application/json",
				"x-fluxer-node-id" to signed.nodeId,
				"x-fluxer-timestamp" to signed.timestamp,
				"x-fluxer-signature" to signed.signature,
			),
			body = body,
		)
	}

	private fun authenticatedHeaders(
		authToken: String,
		withJsonBody: Boolean,
	): Map<String, String> =
		buildMap {
			put("Authorization", authToken)
			if (withJsonBody) put("content-type", "application/json")
		}

	private fun request(
		method: String,
		url: String,
		headers: Map<String, String>,
		body: String?,
	): MeshRelayTransportResult =
		try {
			transport.request(method, url, headers, body)
		} catch (error: Exception) {
			MeshRelayTransportResult.Failure(error.message ?: error.javaClass.simpleName, error)
		}

	private fun <T> execute(
		response: MeshRelayTransportResult,
		parse: (JsonValue.Obj) -> T,
	): MeshRelayResult<T> =
		when (response) {
			is MeshRelayTransportResult.Failure ->
				MeshRelayResult.Failed(MeshRelayError.Unavailable(response.message))
			is MeshRelayTransportResult.Response -> {
				if (response.status !in 200..299) {
					return MeshRelayResult.Failed(relayError(response.status, response.body))
				}
				try {
					val parsed = MeshJson.parse(response.body) as? JsonValue.Obj
						?: throw JsonParseException("Relay response must be a JSON object")
					MeshRelayResult.Ok(parse(parsed))
				} catch (error: Exception) {
					MeshRelayResult.Failed(
						MeshRelayError.Unavailable(
							"invalid_relay_response: ${error.message ?: error.javaClass.simpleName}",
						),
					)
				}
			}
		}

	private fun externallyVisiblePath(url: String): String {
		val parsed = URI(url)
		val parsedBase = URI(baseUrl)
		var pathname = parsed.rawPath ?: parsed.path
		val prefix = (parsedBase.rawPath ?: parsedBase.path).trimEnd('/')
		if (prefix.isNotEmpty() && (pathname == prefix || pathname.startsWith("$prefix/"))) {
			pathname = pathname.removePrefix(prefix).ifEmpty { "/" }
		}
		return pathname + (parsed.rawQuery?.let { "?$it" } ?: "")
	}

	companion object {
		fun buildDeviceRegistrationSigningBytes(
			userId: String,
			timestamp: String,
			nodeId: String,
			signingPublicKey: String,
			encryptionPublicKey: String,
		): ByteArray =
			(
				"$MESH_DEVICE_REGISTRATION_CONTEXT\n" +
					"$userId\n" +
					"$timestamp\n" +
					"$nodeId\n" +
					"$signingPublicKey\n" +
					"$encryptionPublicKey"
			).toByteArray(Charsets.UTF_8)
	}
}

private fun buildMeshDeviceRegistrationSigningBytes(
	userId: String,
	timestamp: String,
	nodeId: String,
	signingPublicKey: String,
	encryptionPublicKey: String,
): ByteArray =
	MeshInboxClient.buildDeviceRegistrationSigningBytes(
		userId = userId,
		timestamp = timestamp,
		nodeId = nodeId,
		signingPublicKey = signingPublicKey,
		encryptionPublicKey = encryptionPublicKey,
	)

private fun normalizeInboxBaseUrl(value: String): String {
	val normalized = value.trim().trimEnd('/')
	val uri = try {
		URI(normalized)
	} catch (_: Exception) {
		throw IllegalArgumentException("api_base_url is not a valid URL")
	}
	if ((uri.scheme != "http" && uri.scheme != "https") || uri.host.isNullOrBlank()) {
		throw IllegalArgumentException("api_base_url must be an http(s) URL")
	}
	return normalized
}

private fun formatInboxTimestamp(ms: Long): String =
	MESH_INBOX_TIMESTAMP_FORMATTER.format(Instant.ofEpochMilli(ms))

private fun parseDevice(value: JsonValue?): MeshRegisteredDevice {
	val obj = value as? JsonValue.Obj
		?: throw JsonParseException("Mesh device must be a JSON object")
	return MeshRegisteredDevice(
		userId = requiredString(obj, "user_id"),
		nodeId = requiredString(obj, "node_id"),
		signingPublicKey = requiredString(obj, "signing_public_key"),
		encryptionPublicKey = requiredString(obj, "encryption_public_key"),
		createdAt = requiredString(obj, "created_at"),
		updatedAt = requiredString(obj, "updated_at"),
		online = (obj.values["online"] as? JsonValue.Bool)?.value ?: true,
	)
}

private fun parseInboxEntry(value: JsonValue): MeshInboxRelayEntry {
	val obj = value as? JsonValue.Obj
		?: throw JsonParseException("Inbox entry must be a JSON object")
	return MeshInboxRelayEntry(
		messageId = requiredString(obj, "message_id"),
		senderNodeId = requiredString(obj, "sender_node_id"),
		spaceId = requiredString(obj, "space_id"),
		envelope = requiredString(obj, "envelope"),
		expiresAt = requiredString(obj, "expires_at"),
		targetCount = requiredLong(obj, "target_count").toInt(),
	)
}

private fun relayError(status: Int, body: String): MeshRelayError {
	val code = try {
		val parsed = MeshJson.parse(body) as? JsonValue.Obj
		(parsed?.values?.get("error") as? JsonValue.Str)?.value
	} catch (_: Exception) {
		null
	} ?: "http_$status"
	return if (status >= 500) {
		MeshRelayError.Unavailable("$code (HTTP $status)")
	} else {
		MeshRelayError.Rejected(status, code)
	}
}

private fun requiredString(payload: JsonValue.Obj, key: String): String =
	(payload.values[key] as? JsonValue.Str)?.value
		?: throw JsonParseException("Relay response field $key must be a string")

private fun requiredBool(payload: JsonValue.Obj, key: String): Boolean =
	(payload.values[key] as? JsonValue.Bool)?.value
		?: throw JsonParseException("Relay response field $key must be a boolean")

private fun requiredLong(payload: JsonValue.Obj, key: String): Long =
	(payload.values[key] as? JsonValue.Num)?.value
		?: throw JsonParseException("Relay response field $key must be an integer")

private fun requiredArray(payload: JsonValue.Obj, key: String): JsonValue.Arr =
	payload.values[key] as? JsonValue.Arr
		?: throw JsonParseException("Relay response field $key must be an array")
