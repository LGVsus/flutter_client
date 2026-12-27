// SPDX-License-Identifier: AGPL-3.0-or-later

package dev.fluxer.mesh

import dev.fluxer.mesh.json.JsonValue
import dev.fluxer.mesh.json.MeshJson
import java.nio.file.Files
import java.nio.file.Path

private fun fixtureString(root: JsonValue.Obj, path: String): String {
	var current: JsonValue = root
	for (segment in path.split('.')) {
		current = (current as JsonValue.Obj).values[segment]
			?: throw AssertionError("Missing fixture field $path")
	}
	return (current as JsonValue.Str).value
}

private fun fixtureLong(root: JsonValue.Obj, key: String): Long =
	((root.values[key] as? JsonValue.Num)?.value) ?: throw AssertionError("Missing fixture number $key")

private fun fixtureIdentity(root: JsonValue.Obj, prefix: String): Pair<MeshSigningIdentity, MeshEncryptionIdentity> {
	val signing = MeshSigningIdentity(
		nodeId = fixtureString(root, "$prefix.nodeId"),
		publicKey = importMeshSigningPublicKey(fixtureString(root, "$prefix.signingPublicKey")),
		privateKey = importMeshSigningPrivateKey(fixtureString(root, "$prefix.signingPrivateKey")),
	)
	val encryption = MeshEncryptionIdentity(
		publicKey = importMeshEncryptionPublicKey(fixtureString(root, "$prefix.encryptionPublicKey")),
		privateKey = importMeshEncryptionPrivateKey(fixtureString(root, "$prefix.encryptionPrivateKey")),
		publicKeyBase64Url = fixtureString(root, "$prefix.encryptionPublicKey"),
		privateKeyBase64Url = fixtureString(root, "$prefix.encryptionPrivateKey"),
	)
	return signing to encryption
}

private fun checkInbox(condition: Boolean, message: String) {
	if (!condition) throw AssertionError(message)
}

fun main() {
	val path = Path.of(
		System.getProperty("mesh.inbox.fixture")
			?: "packages/fluxer_mesh/android/mesh-core/src/test/resources/mesh-inbox-vector.json",
	)
	val fixture = MeshJson.parse(Files.readString(path)) as JsonValue.Obj
	val now = fixtureLong(fixture, "now")
	val messageId = fixtureString(fixture, "messageId")
	val spaceId = fixtureString(fixture, "spaceId")
	val expectedBodyCanonical = fixtureString(fixture, "expectedBodyCanonical")
	val sender = fixtureIdentity(fixture, "sender")
	val recipient = fixtureIdentity(fixture, "recipient")
	val serialized = fixtureString(fixture, "envelope")

	val opened = openMeshEnvelope(
		serialized = serialized,
		identity = recipient.first,
		encryptionIdentity = recipient.second,
		nowMs = now,
	)
	checkInbox(opened.envelope.messageId == messageId, "Opened message id")
	checkInbox(opened.envelope.spaceId == spaceId, "Opened space id")
	checkInbox(opened.envelope.senderNodeId == sender.first.nodeId, "Opened sender node id")
	checkInbox(opened.payload.kind == "message", "Opened payload kind")
	checkInbox(MeshJson.canonical(opened.payload.body) == expectedBodyCanonical, "Opened payload body parity")

	expectInboxError("expired envelope") {
		openMeshEnvelope(
			serialized = serialized,
			identity = recipient.first,
			encryptionIdentity = recipient.second,
			nowMs = now + 60_001,
		)
	}
	expectInboxError("sender is not a target") {
		openMeshEnvelope(
			serialized = serialized,
			identity = sender.first,
			encryptionIdentity = sender.second,
			nowMs = now,
		)
	}
	val tampered = serialized.replace("\"signature\":\"ed25519:", "\"signature\":\"ed25519:AAAA")
	expectInboxError("tampered signature") {
		openMeshEnvelope(
			serialized = tampered,
			identity = recipient.first,
			encryptionIdentity = recipient.second,
			nowMs = now,
		)
	}

	val body = MeshJson.parse(expectedBodyCanonical) as JsonValue.Obj
	val sealed = sealMeshEnvelope(
		identity = recipient.first,
		messageId = "msg_native_fixture_01",
		spaceId = spaceId,
		targets = listOf(
			MeshSealedTarget(
				nodeId = sender.first.nodeId,
				encryptionPublicKey = sender.second.publicKeyBase64Url,
			),
		),
		body = body,
		createdAtMs = now,
		expiresAtMs = now + 60_000,
	)
	val reopened = openMeshEnvelope(
		serialized = sealed,
		identity = sender.first,
		encryptionIdentity = sender.second,
		nowMs = now,
	)
	checkInbox(reopened.payload.messageId == "msg_native_fixture_01", "Round trip message id")
	checkInbox(MeshJson.canonical(reopened.payload.body) == expectedBodyCanonical, "Round trip payload body")

	println("mesh inbox: all checks passed")
}

private inline fun expectInboxError(label: String, block: () -> Unit) {
	try {
		block()
	} catch (_: MeshCryptoException) {
		return
	}
	throw AssertionError("$label: expected MeshCryptoException")
}
