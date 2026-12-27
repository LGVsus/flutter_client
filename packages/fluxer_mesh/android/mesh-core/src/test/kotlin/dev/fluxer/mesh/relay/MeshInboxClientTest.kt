package dev.fluxer.mesh.relay

import dev.fluxer.mesh.buildRelayRequestSigningBytes
import dev.fluxer.mesh.exportMeshEncryptionPublicKey
import dev.fluxer.mesh.exportMeshSigningPublicKey
import dev.fluxer.mesh.generateMeshEncryptionIdentity
import dev.fluxer.mesh.generateMeshSigningIdentity
import dev.fluxer.mesh.importMeshSigningPublicKey
import dev.fluxer.mesh.json.JsonValue
import dev.fluxer.mesh.json.MeshJson
import dev.fluxer.mesh.verifyMeshBytes
import dev.fluxer.mesh.verifyRelayRequestSignature
import java.net.URI

fun main() {
	runInboxClientTest()
	println("mesh inbox client: all checks passed")
}

private const val NOW_MS = 1798329600000L
private const val EXPIRES_MS = NOW_MS + 30L * 24L * 60L * 60L * 1000L
private const val CREATED_AT = "2026-12-27T00:00:00.000Z"
private const val EXPIRES_AT = "2027-01-26T00:00:00.000Z"
private const val API_BASE = "https://chat.example/api"
private const val AUTH_TOKEN = "session_token"

private class InboxMockTransport(
	private val sender: dev.fluxer.mesh.MeshSigningIdentity,
	private val recipient: dev.fluxer.mesh.MeshSigningIdentity,
	private val recipientEncryptionPublicKey: String,
) : MeshHttpTransport {
	var envelope: String? = null
	var lastMessageId: String? = null
	var acked = false
	var sawRegistration = false
	var sawSignedEnqueue = false
	var sawSignedPull = false
	var sawSignedAck = false

	override fun request(
		method: String,
		url: String,
		headers: Map<String, String>,
		body: String?,
	): MeshRelayTransportResult {
		val uri = URI(url)
		val path = uri.path
		check(uri.scheme == "https" && uri.host == "chat.example") { "unexpected URL $url" }
		return when {
			method == "POST" && path == "/api/relay/v2/devices" -> handleRegister(headers, body)
			method == "POST" && path == "/api/relay/v2/devices/query" -> handleQuery(headers, body)
			method == "POST" && path == "/api/relay/v2/inbox/enqueue" ->
				handleEnqueue(headers, body)
			method == "POST" && path == "/api/relay/v2/inbox/pull" -> handlePull(headers, body)
			method == "POST" && path == "/api/relay/v2/inbox/ack" -> handleAck(headers, body)
			else -> error("unexpected request $method $url")
		}
	}

	private fun handleRegister(
		headers: Map<String, String>,
		body: String?,
	): MeshRelayTransportResult.Response {
		check(headers["Authorization"] == AUTH_TOKEN) { "missing device auth" }
		val obj = MeshJson.parse(body!!) as JsonValue.Obj
		val nodeId = str(obj, "node_id")
		val signingKey = str(obj, "signing_public_key")
		val encryptionKey = str(obj, "encryption_public_key")
		val timestamp = str(obj, "timestamp")
		val proof = str(obj, "proof")
		check(nodeId == sender.nodeId) { "wrong registration node" }
		check(signingKey == exportMeshSigningPublicKey(sender.publicKey)) { "wrong signing key" }
		check(proof.isNotBlank()) { "missing proof" }
		check(
			verifyMeshBytes(
				MeshInboxClient.buildDeviceRegistrationSigningBytes(
					userId = "user_alice",
					timestamp = timestamp,
					nodeId = nodeId,
					signingPublicKey = signingKey,
					encryptionPublicKey = encryptionKey,
				),
				proof,
				sender.publicKey,
			),
		) { "registration proof invalid" }
		sawRegistration = true
		val device = MeshJson.obj(
			"user_id" to MeshJson.str("user_alice"),
			"node_id" to MeshJson.str(nodeId),
			"signing_public_key" to MeshJson.str(signingKey),
			"encryption_public_key" to MeshJson.str(encryptionKey),
			"created_at" to MeshJson.str(CREATED_AT),
			"updated_at" to MeshJson.str(CREATED_AT),
		)
		return jsonResponse(
			MeshJson.obj(
				"device" to device,
				"created" to MeshJson.bool(true),
			),
		)
	}

	private fun handleQuery(
		headers: Map<String, String>,
		body: String?,
	): MeshRelayTransportResult.Response {
		check(headers["Authorization"] == AUTH_TOKEN) { "missing query auth" }
		val obj = MeshJson.parse(body!!) as JsonValue.Obj
		check(str(obj, "channel_id") == "channel_1") { "wrong query channel" }
		val userIds = (obj.values["user_ids"] as JsonValue.Arr).values.map { (it as JsonValue.Str).value }
		check(userIds == listOf("user_bob")) { "wrong query users" }
		val device = MeshJson.obj(
			"user_id" to MeshJson.str("user_bob"),
			"node_id" to MeshJson.str(recipient.nodeId),
			"signing_public_key" to MeshJson.str(exportMeshSigningPublicKey(recipient.publicKey)),
			"encryption_public_key" to MeshJson.str(recipientEncryptionPublicKey),
			"created_at" to MeshJson.str(CREATED_AT),
			"updated_at" to MeshJson.str(CREATED_AT),
		)
		val user = MeshJson.obj(
			"user_id" to MeshJson.str("user_bob"),
			"devices" to JsonValue.Arr(listOf(device)),
		)
		return jsonResponse(
			MeshJson.obj("users" to JsonValue.Arr(listOf(user))),
		)
	}

	private fun handleEnqueue(
		headers: Map<String, String>,
		body: String?,
	): MeshRelayTransportResult.Response {
		check(headers["Authorization"] == null) { "signed inbox must not carry bearer auth" }
		verifySigned(sender, "/relay/v2/inbox/enqueue", headers, body!!)
		val obj = MeshJson.parse(body) as JsonValue.Obj
		val targets = (obj.values["target_devices"] as JsonValue.Arr).values.map {
			(it as JsonValue.Str).value
		}
		check(targets == listOf(recipient.nodeId)) { "unexpected envelope targets $targets" }
		val messageId = str(obj, "message_id")
		val spaceId = str(obj, "space_id")
		check(spaceId == "space_1") { "wrong space" }
		envelope = str(obj, "envelope")
		lastMessageId = messageId
		sawSignedEnqueue = true
		return jsonResponse(
			MeshJson.obj(
				"duplicate" to MeshJson.bool(false),
				"target_count" to MeshJson.num(1),
				"expires_at" to MeshJson.str(EXPIRES_AT),
			),
		)
	}

	private fun handlePull(
		headers: Map<String, String>,
		body: String?,
	): MeshRelayTransportResult.Response {
		verifySigned(recipient, "/relay/v2/inbox/pull", headers, body!!)
		val messageId = checkNotNull(lastMessageId) { "no envelope enqueued" }
		val entry = MeshJson.obj(
			"message_id" to MeshJson.str(messageId),
			"sender_node_id" to MeshJson.str(sender.nodeId),
			"space_id" to MeshJson.str("space_1"),
			"envelope" to MeshJson.str(checkNotNull(envelope)),
			"expires_at" to MeshJson.str(EXPIRES_AT),
			"target_count" to MeshJson.num(1),
		)
		sawSignedPull = true
		return jsonResponse(
			MeshJson.obj(
				"entries" to JsonValue.Arr(listOf(entry)),
				"has_more" to MeshJson.bool(false),
			),
		)
	}

	private fun handleAck(
		headers: Map<String, String>,
		body: String?,
	): MeshRelayTransportResult.Response {
		verifySigned(recipient, "/relay/v2/inbox/ack", headers, body!!)
		val obj = MeshJson.parse(body) as JsonValue.Obj
		check(str(obj, "sender_node_id") == sender.nodeId) { "wrong ack sender" }
		check(str(obj, "message_id") == lastMessageId) { "wrong ack message" }
		acked = true
		sawSignedAck = true
		return jsonResponse(
			MeshJson.obj(
				"remaining" to MeshJson.num(0),
				"deleted" to MeshJson.bool(true),
			),
		)
	}

	private fun verifySigned(
		identity: dev.fluxer.mesh.MeshSigningIdentity,
		path: String,
		headers: Map<String, String>,
		body: String,
	) {
		val nodeId = headers["x-fluxer-node-id"]
		val timestamp = headers["x-fluxer-timestamp"]
		val signature = headers["x-fluxer-signature"]
		check(nodeId == identity.nodeId) { "wrong signer node $nodeId" }
		val expected = buildRelayRequestSigningBytes("POST", path, checkNotNull(timestamp), body)
		check(expected.isNotEmpty())
		check(
			verifyRelayRequestSignature(
				"POST",
				path,
				timestamp,
				body,
				signature!!,
				identity.publicKey,
			),
		) { "invalid signature for $path" }
	}

	private fun jsonResponse(value: JsonValue): MeshRelayTransportResult.Response =
		MeshRelayTransportResult.Response(200, MeshJson.canonical(value))

	private fun str(obj: JsonValue.Obj, key: String): String =
		(obj.values[key] as JsonValue.Str).value
}

private fun runInboxClientTest() {
	val sender = generateMeshSigningIdentity()
	val recipient = generateMeshSigningIdentity()
	val senderEncryption = generateMeshEncryptionIdentity()
	val recipientEncryption = generateMeshEncryptionIdentity()
	val mock =
		InboxMockTransport(
			sender = sender,
			recipient = recipient,
			recipientEncryptionPublicKey = exportMeshEncryptionPublicKey(recipientEncryption.publicKey),
		)
	val senderClient =
		MeshInboxClient(
			identity = sender,
			encryptionIdentity = senderEncryption,
			transport = mock,
			baseUrl = API_BASE,
			clock = { NOW_MS },
		)
	val registration = senderClient.registerDevice("user_alice", AUTH_TOKEN).okOrThrow()
	check(mock.sawRegistration) { "registration was not sent" }
	check(registration.created) { "registration created flag lost" }
	check(registration.device.nodeId == sender.nodeId) { "registration node mismatch" }

	val sent =
		senderClient.sendMessage(
			spaceId = "space_1",
			channelId = "channel_1",
			recipientUserIds = listOf("user_bob", "user_bob"),
			body = MeshJson.obj("text" to MeshJson.str("hola")),
			authToken = AUTH_TOKEN,
		).okOrThrow()
	check(mock.sawSignedEnqueue) { "enqueue was not signed and sent" }
	check(sent.messageId.startsWith("msg_")) { "message id prefix missing" }
	check(sent.targetCount == 1) { "target count mismatch" }
	check(sent.createdAt == CREATED_AT) { "created timestamp mismatch: ${sent.createdAt}" }
	check(sent.expiresAt == EXPIRES_AT) { "expires timestamp mismatch: ${sent.expiresAt}" }

	val recipientClient =
		MeshInboxClient(
			identity = recipient,
			encryptionIdentity = recipientEncryption,
			transport = mock,
			baseUrl = API_BASE,
			clock = { NOW_MS },
		)
	val page = recipientClient.pullInbox(limit = 10).okOrThrow()
	check(mock.sawSignedPull) { "pull was not signed and sent" }
	check(!page.hasMore) { "pull has_more mismatch" }
	check(page.entries.size == 1) { "pull entry count mismatch" }
	val entry = page.entries.single()
	check(entry.messageId == sent.messageId) { "entry message id mismatch" }
	check(entry.senderNodeId == sender.nodeId) { "entry sender mismatch" }
	check(entry.spaceId == "space_1") { "entry space mismatch" }
	val opened = recipientClient.openEntry(entry)
	check(opened.kind == "message") { "opened kind mismatch" }
	check((opened.body.values["text"] as JsonValue.Str).value == "hola") { "opened body mismatch" }
	val ack = recipientClient.ackInbox(entry.senderNodeId, entry.messageId).okOrThrow()
	check(mock.sawSignedAck && ack.deleted && ack.remaining == 0) { "ack mismatch" }
	check(sender.nodeId != recipient.nodeId)
}

private fun <T> MeshRelayResult<T>.okOrThrow(): T =
	when (this) {
		is MeshRelayResult.Ok -> value
		is MeshRelayResult.Failed -> error("Relay call failed: ${error.message}")
	}
