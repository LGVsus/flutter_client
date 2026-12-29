// SPDX-License-Identifier: AGPL-3.0-or-later

package dev.fluxer.mesh

import dev.fluxer.mesh.json.JsonParseException
import dev.fluxer.mesh.json.JsonValue
import dev.fluxer.mesh.json.MeshJson
import java.security.SecureRandom
import java.time.Instant
import java.time.format.DateTimeFormatterBuilder

const val MESH_INBOX_ENVELOPE_VERSION = 1L
const val MESH_INBOX_AEAD_ALG = MESH_AEAD_ALG
const val MESH_INBOX_MAX_TARGETS = 256
const val MESH_INBOX_DEFAULT_TTL_MS = 30L * 24L * 60L * 60L * 1000L

private val MESH_INBOX_TIMESTAMP_FORMATTER = DateTimeFormatterBuilder().appendInstant(3).toFormatter()
private val MESH_INBOX_MESSAGE_ID_PATTERN = Regex("^[A-Za-z0-9_-]{1,128}$")
private val MESH_INBOX_PAYLOAD_KINDS = setOf(
	"message",
	"message_edit",
	"message_delete",
	"message_reaction",
	"thumbnail",
	"control",
	"receipt",
)

data class MeshSealedTarget(
	val nodeId: String,
	val encryptionPublicKey: String,
)

data class MeshSealedPayload(
	val messageId: String,
	val spaceId: String,
	val kind: String,
	val body: JsonValue.Obj,
)

data class MeshSealedKeyEntry(
	val targetNodeId: String,
	val alg: String,
	val ephemeralPublicKey: String,
	val nonce: String,
	val ciphertext: String,
)

data class MeshSealedEnvelope(
	val version: Long,
	val messageId: String,
	val spaceId: String,
	val senderNodeId: String,
	val senderSigningPublicKey: String,
	val createdAt: String,
	val expiresAt: String,
	val targetDevices: List<String>,
	val payloadNonce: String,
	val payloadCiphertext: String,
	val keys: List<MeshSealedKeyEntry>,
	val signature: String,
)

data class MeshOpenedEnvelope(
	val envelope: MeshSealedEnvelope,
	val payload: MeshSealedPayload,
)

fun sealMeshEnvelope(
	identity: MeshSigningIdentity,
	messageId: String,
	spaceId: String,
	targets: List<MeshSealedTarget>,
	body: JsonValue.Obj,
	kind: String = "message",
	createdAtMs: Long = System.currentTimeMillis(),
	expiresAtMs: Long = createdAtMs + MESH_INBOX_DEFAULT_TTL_MS,
): String {
	if (!MESH_INBOX_MESSAGE_ID_PATTERN.matches(messageId)) {
		throw MeshCryptoException("invalid_message_id", "Mesh inbox message id is invalid")
	}
	if (spaceId.isBlank()) {
		throw MeshCryptoException("invalid_space_id", "Mesh inbox space id is invalid")
	}
	if (kind !in MESH_INBOX_PAYLOAD_KINDS) {
		throw MeshCryptoException("invalid_payload_kind", "Unsupported mesh inbox payload kind")
	}
	if (targets.isEmpty() || targets.size > MESH_INBOX_MAX_TARGETS) {
		throw MeshCryptoException("invalid_targets", "Invalid target device count")
	}
	val targetIds = targets.map { it.nodeId }.sorted()
	if (targetIds.distinct().size != targetIds.size) {
		throw MeshCryptoException("duplicate_target", "Duplicate target device")
	}
	for (target in targets) {
		if (!isValidMeshNodeId(target.nodeId)) {
			throw MeshCryptoException("invalid_target", "Invalid target node id")
		}
		val raw = decodeBase64Url(target.encryptionPublicKey)
		if (raw == null || raw.size != 32) {
			throw MeshCryptoException("invalid_target", "Target X25519 public key is invalid")
		}
	}
	if (expiresAtMs <= createdAtMs) {
		throw MeshCryptoException("invalid_ttl", "Mesh inbox envelope expiry must be after creation")
	}
	val createdAt = formatInboxTimestamp(createdAtMs)
	val expiresAt = formatInboxTimestamp(expiresAtMs)
	val senderSigningPublicKey = exportMeshSigningPublicKey(identity.publicKey)
	val base = envelopeBaseJson(
		messageId = messageId,
		spaceId = spaceId,
		senderNodeId = identity.nodeId,
		senderSigningPublicKey = senderSigningPublicKey,
		createdAt = createdAt,
		expiresAt = expiresAt,
		targetDevices = targetIds,
	)
	val contentKey = generateMeshGroupKey()
	val payloadNonce = randomBytes(MESH_AEAD_NONCE_BYTES)
	val payloadJson = MeshJson.obj(
		"message_id" to MeshJson.str(messageId),
		"space_id" to MeshJson.str(spaceId),
		"kind" to MeshJson.str(kind),
		"body" to body,
	)
	val payloadPlaintext = MeshJson.canonical(payloadJson).toByteArray(Charsets.UTF_8)
	val payloadAad = MeshJson.canonical(base).toByteArray(Charsets.UTF_8)
	val encryptedPayload = encryptMeshBytes(contentKey, payloadPlaintext, payloadAad, payloadNonce)
	val sortedTargets = targets.sortedBy { it.nodeId }
	val keyEntries = sortedTargets.map { target ->
		val aad = wrapAad(
			messageId = messageId,
			spaceId = spaceId,
			senderNodeId = identity.nodeId,
			targetNodeId = target.nodeId,
			recipientPublicKey = target.encryptionPublicKey,
		).toByteArray(Charsets.UTF_8)
		val wrapped = wrapMeshGroupKey(
			groupKey = contentKey,
			recipientPublicKey = importMeshEncryptionPublicKey(target.encryptionPublicKey),
			aad = aad,
		)
		MeshSealedKeyEntry(
			targetNodeId = target.nodeId,
			alg = wrapped.alg,
			ephemeralPublicKey = wrapped.ephemeralPublicKey,
			nonce = wrapped.nonce,
			ciphertext = wrapped.ciphertext,
		)
	}
	contentKey.fill(0)
	val unsigned = unsignedEnvelopeJson(
		version = MESH_INBOX_ENVELOPE_VERSION,
		messageId = messageId,
		spaceId = spaceId,
		senderNodeId = identity.nodeId,
		senderSigningPublicKey = senderSigningPublicKey,
		createdAt = createdAt,
		expiresAt = expiresAt,
		targetDevices = targetIds,
		payloadAlg = MESH_INBOX_AEAD_ALG,
		payloadNonce = encryptedPayload.nonce,
		payloadCiphertext = encryptedPayload.ciphertext,
		keys = keyEntries,
	)
	val signature = signMeshBytes(
		MeshJson.canonical(unsigned).toByteArray(Charsets.UTF_8),
		identity.privateKey,
	)
	val envelope = withSignature(unsigned, signature)
	return MeshJson.canonical(envelope)
}

fun openMeshEnvelope(
	serialized: String,
	identity: MeshSigningIdentity,
	encryptionIdentity: MeshEncryptionIdentity,
	nowMs: Long = System.currentTimeMillis(),
	checkExpiry: Boolean = true,
): MeshOpenedEnvelope {
	val parsed = try {
		MeshJson.parse(serialized)
	} catch (error: JsonParseException) {
		throw MeshCryptoException("invalid_envelope", "Envelope is not valid JSON: ${error.message}")
	}
	val envelope = parseSealedEnvelope(parsed)
	val senderKey = try {
		importMeshSigningPublicKey(envelope.senderSigningPublicKey)
	} catch (error: Exception) {
		throw MeshCryptoException("invalid_envelope", "Envelope sender signing key is invalid")
	}
	if (deriveMeshNodeId(senderKey) != envelope.senderNodeId) {
		throw MeshCryptoException("invalid_envelope", "Envelope sender node id does not match its signing key")
	}
	val unsigned = unsignedEnvelopeJson(
		version = envelope.version,
		messageId = envelope.messageId,
		spaceId = envelope.spaceId,
		senderNodeId = envelope.senderNodeId,
		senderSigningPublicKey = envelope.senderSigningPublicKey,
		createdAt = envelope.createdAt,
		expiresAt = envelope.expiresAt,
		targetDevices = envelope.targetDevices,
		payloadAlg = MESH_INBOX_AEAD_ALG,
		payloadNonce = envelope.payloadNonce,
		payloadCiphertext = envelope.payloadCiphertext,
		keys = envelope.keys,
	)
	val validSignature = verifyMeshBytes(
		MeshJson.canonical(unsigned).toByteArray(Charsets.UTF_8),
		envelope.signature,
		senderKey,
	)
	if (!validSignature) {
		throw MeshCryptoException("invalid_signature", "Envelope signature is invalid")
	}
	if (checkExpiry) {
		val expiresAt = try {
			Instant.parse(envelope.expiresAt).toEpochMilli()
		} catch (error: Exception) {
			throw MeshCryptoException("invalid_envelope", "Envelope expiry is invalid")
		}
		if (expiresAt <= nowMs) {
			throw MeshCryptoException("expired", "Envelope has expired")
		}
	}
	if (identity.nodeId !in envelope.targetDevices) {
		throw MeshCryptoException("not_addressed", "Envelope is not addressed to this device")
	}
	val keyEntry = envelope.keys.firstOrNull { it.targetNodeId == identity.nodeId }
		?: throw MeshCryptoException("missing_key", "Envelope has no key for this device")
	val wrapAadBytes = wrapAad(
		messageId = envelope.messageId,
		spaceId = envelope.spaceId,
		senderNodeId = envelope.senderNodeId,
		targetNodeId = identity.nodeId,
		recipientPublicKey = encryptionIdentity.publicKeyBase64Url,
	).toByteArray(Charsets.UTF_8)
	val contentKey = unwrapMeshGroupKey(
		envelope = MeshGroupKeyEnvelope(
			ephemeralPublicKey = keyEntry.ephemeralPublicKey,
			nonce = keyEntry.nonce,
			ciphertext = keyEntry.ciphertext,
			alg = keyEntry.alg,
		),
		recipientPrivateKey = encryptionIdentity.privateKey,
		aad = wrapAadBytes,
	)
	try {
		val payloadBase = envelopeBaseJson(
			messageId = envelope.messageId,
			spaceId = envelope.spaceId,
			senderNodeId = envelope.senderNodeId,
			senderSigningPublicKey = envelope.senderSigningPublicKey,
			createdAt = envelope.createdAt,
			expiresAt = envelope.expiresAt,
			targetDevices = envelope.targetDevices,
		)
		val payloadPlaintext = decryptMeshBytes(
			key = contentKey,
			nonce = envelope.payloadNonce,
			ciphertext = envelope.payloadCiphertext,
			aad = MeshJson.canonical(payloadBase).toByteArray(Charsets.UTF_8),
		)
		val payloadValue = try {
			MeshJson.parse(String(payloadPlaintext, Charsets.UTF_8))
		} catch (error: Exception) {
			throw MeshCryptoException("invalid_payload", "Decrypted payload is not valid JSON")
		}
		val payloadObject = payloadValue as? JsonValue.Obj
			?: throw MeshCryptoException("invalid_payload", "Decrypted payload must be a JSON object")
		val payloadMessageId = (payloadObject.values["message_id"] as? JsonValue.Str)?.value
		val payloadSpaceId = (payloadObject.values["space_id"] as? JsonValue.Str)?.value
		val payloadKind = (payloadObject.values["kind"] as? JsonValue.Str)?.value
		val body = payloadObject.values["body"] as? JsonValue.Obj
		if (
			payloadMessageId != envelope.messageId ||
			payloadSpaceId != envelope.spaceId ||
			payloadKind == null ||
			payloadKind !in MESH_INBOX_PAYLOAD_KINDS ||
			body == null
		) {
			throw MeshCryptoException("invalid_payload", "Decrypted payload metadata is invalid")
		}
		return MeshOpenedEnvelope(
			envelope = envelope,
			payload = MeshSealedPayload(
				messageId = payloadMessageId,
				spaceId = payloadSpaceId,
				kind = payloadKind,
				body = body,
			),
		)
	} finally {
		contentKey.fill(0)
	}
}

fun parseSealedEnvelope(value: JsonValue): MeshSealedEnvelope {
	val root = value as? JsonValue.Obj
		?: throw MeshCryptoException("invalid_envelope", "Envelope must be a JSON object")
	if ((root.values["v"] as? JsonValue.Num)?.value != MESH_INBOX_ENVELOPE_VERSION) {
		throw MeshCryptoException("invalid_envelope", "Unsupported envelope version")
	}
	val messageId = requiredEnvelopeString(root, "message_id")
	val spaceId = requiredEnvelopeString(root, "space_id")
	val senderNodeId = requiredEnvelopeString(root, "sender_node_id")
	val senderSigningPublicKey = requiredEnvelopeString(root, "sender_signing_public_key")
	if (messageId.isEmpty()) throw MeshCryptoException("invalid_envelope", "Envelope message id is invalid")
	if (spaceId.isEmpty()) throw MeshCryptoException("invalid_envelope", "Envelope space id is invalid")
	if (!isValidMeshNodeId(senderNodeId)) {
		throw MeshCryptoException("invalid_envelope", "Envelope sender node id is invalid")
	}
	if (senderSigningPublicKey.isEmpty()) {
		throw MeshCryptoException("invalid_envelope", "Envelope sender signing key is invalid")
	}
	val createdAt = requiredEnvelopeString(root, "created_at")
	val expiresAt = requiredEnvelopeString(root, "expires_at")
	try {
		Instant.parse(createdAt)
		Instant.parse(expiresAt)
	} catch (error: Exception) {
		throw MeshCryptoException("invalid_envelope", "Envelope timestamps are invalid")
	}
	val targetArray = root.values["target_devices"] as? JsonValue.Arr
		?: throw MeshCryptoException("invalid_envelope", "Envelope target list is invalid")
	val targets = targetArray.values.map { target ->
		val nodeId = (target as? JsonValue.Str)?.value
			?: throw MeshCryptoException("invalid_envelope", "Envelope target list is invalid")
		if (!isValidMeshNodeId(nodeId)) {
			throw MeshCryptoException("invalid_envelope", "Envelope target list is invalid")
		}
		nodeId
	}
	if (targets.isEmpty() || targets.size > MESH_INBOX_MAX_TARGETS || targets.distinct().size != targets.size) {
		throw MeshCryptoException("invalid_envelope", "Envelope target list is invalid")
	}
	val payloadObject = root.values["payload"] as? JsonValue.Obj
		?: throw MeshCryptoException("invalid_envelope", "Envelope payload is invalid")
	if ((payloadObject.values["alg"] as? JsonValue.Str)?.value != MESH_INBOX_AEAD_ALG) {
		throw MeshCryptoException("invalid_envelope", "Envelope payload cipher is invalid")
	}
	val payloadNonce = (payloadObject.values["nonce"] as? JsonValue.Str)?.value
		?: throw MeshCryptoException("invalid_envelope", "Envelope payload cipher is invalid")
	val payloadCiphertext = (payloadObject.values["ciphertext"] as? JsonValue.Str)?.value
		?: throw MeshCryptoException("invalid_envelope", "Envelope payload cipher is invalid")
	val keyArray = root.values["keys"] as? JsonValue.Arr
		?: throw MeshCryptoException("invalid_envelope", "Envelope keys are invalid")
	val keys = keyArray.values.map { entry ->
		val keyObject = entry as? JsonValue.Obj
			?: throw MeshCryptoException("invalid_envelope", "Envelope key entry is invalid")
		val targetNodeId = (keyObject.values["target_node_id"] as? JsonValue.Str)?.value
		val alg = (keyObject.values["alg"] as? JsonValue.Str)?.value
		val ephemeralPublicKey = (keyObject.values["ephemeral_public_key"] as? JsonValue.Str)?.value
		val nonce = (keyObject.values["nonce"] as? JsonValue.Str)?.value
		val ciphertext = (keyObject.values["ciphertext"] as? JsonValue.Str)?.value
		if (
			targetNodeId == null ||
			!isValidMeshNodeId(targetNodeId) ||
			alg != MESH_INBOX_AEAD_ALG ||
			ephemeralPublicKey == null ||
			nonce == null ||
			ciphertext == null
		) {
			throw MeshCryptoException("invalid_envelope", "Envelope key entry is invalid")
		}
		MeshSealedKeyEntry(
			targetNodeId = targetNodeId,
			alg = alg,
			ephemeralPublicKey = ephemeralPublicKey,
			nonce = nonce,
			ciphertext = ciphertext,
		)
	}
	val signature = (root.values["signature"] as? JsonValue.Str)?.value
		?: throw MeshCryptoException("invalid_envelope", "Envelope signature is missing")
	return MeshSealedEnvelope(
		version = MESH_INBOX_ENVELOPE_VERSION,
		messageId = messageId,
		spaceId = spaceId,
		senderNodeId = senderNodeId,
		senderSigningPublicKey = senderSigningPublicKey,
		createdAt = createdAt,
		expiresAt = expiresAt,
		targetDevices = targets,
		payloadNonce = payloadNonce,
		payloadCiphertext = payloadCiphertext,
		keys = keys,
		signature = signature,
	)
}

private fun requiredEnvelopeString(root: JsonValue.Obj, key: String): String =
	(root.values[key] as? JsonValue.Str)?.value
		?: throw MeshCryptoException("invalid_envelope", "Envelope field $key is invalid")

private fun formatInboxTimestamp(ms: Long): String =
	MESH_INBOX_TIMESTAMP_FORMATTER.format(Instant.ofEpochMilli(ms))

private fun randomBytes(size: Int): ByteArray =
	ByteArray(size).also { SecureRandom().nextBytes(it) }

private fun wrapAad(
	messageId: String,
	spaceId: String,
	senderNodeId: String,
	targetNodeId: String,
	recipientPublicKey: String,
): String =
	MeshJson.canonical(
		MeshJson.obj(
			"message_id" to MeshJson.str(messageId),
			"space_id" to MeshJson.str(spaceId),
			"sender_node_id" to MeshJson.str(senderNodeId),
			"target_node_id" to MeshJson.str(targetNodeId),
			"recipient_public_key" to MeshJson.str(recipientPublicKey),
		),
	)

private fun envelopeBaseJson(
	messageId: String,
	spaceId: String,
	senderNodeId: String,
	senderSigningPublicKey: String,
	createdAt: String,
	expiresAt: String,
	targetDevices: List<String>,
): JsonValue.Obj =
	MeshJson.obj(
		"v" to MeshJson.num(MESH_INBOX_ENVELOPE_VERSION),
		"message_id" to MeshJson.str(messageId),
		"space_id" to MeshJson.str(spaceId),
		"sender_node_id" to MeshJson.str(senderNodeId),
		"sender_signing_public_key" to MeshJson.str(senderSigningPublicKey),
		"created_at" to MeshJson.str(createdAt),
		"expires_at" to MeshJson.str(expiresAt),
		"target_devices" to JsonValue.Arr(targetDevices.map { MeshJson.str(it) }),
	)

private fun unsignedEnvelopeJson(
	version: Long,
	messageId: String,
	spaceId: String,
	senderNodeId: String,
	senderSigningPublicKey: String,
	createdAt: String,
	expiresAt: String,
	targetDevices: List<String>,
	payloadAlg: String,
	payloadNonce: String,
	payloadCiphertext: String,
	keys: List<MeshSealedKeyEntry>,
): JsonValue.Obj =
	MeshJson.obj(
		"v" to MeshJson.num(version),
		"message_id" to MeshJson.str(messageId),
		"space_id" to MeshJson.str(spaceId),
		"sender_node_id" to MeshJson.str(senderNodeId),
		"sender_signing_public_key" to MeshJson.str(senderSigningPublicKey),
		"created_at" to MeshJson.str(createdAt),
		"expires_at" to MeshJson.str(expiresAt),
		"target_devices" to JsonValue.Arr(targetDevices.map { MeshJson.str(it) }),
		"payload" to
			MeshJson.obj(
				"alg" to MeshJson.str(payloadAlg),
				"nonce" to MeshJson.str(payloadNonce),
				"ciphertext" to MeshJson.str(payloadCiphertext),
			),
		"keys" to
			JsonValue.Arr(
				keys.map { entry ->
					MeshJson.obj(
						"target_node_id" to MeshJson.str(entry.targetNodeId),
						"alg" to MeshJson.str(entry.alg),
						"ephemeral_public_key" to MeshJson.str(entry.ephemeralPublicKey),
						"nonce" to MeshJson.str(entry.nonce),
						"ciphertext" to MeshJson.str(entry.ciphertext),
					)
				},
			),
	)

private fun withSignature(unsigned: JsonValue.Obj, signature: String): JsonValue.Obj =
	JsonValue.Obj(LinkedHashMap(unsigned.values).apply { put("signature", MeshJson.str(signature)) })
