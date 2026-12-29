package com.fluxer.mesh

import android.content.Context
import dev.fluxer.mesh.MESH_INBOX_DEFAULT_TTL_MS
import dev.fluxer.mesh.MeshEncryptionIdentity
import dev.fluxer.mesh.MeshSigningIdentity
import dev.fluxer.mesh.deriveMeshEncryptionPublicKey
import dev.fluxer.mesh.deriveMeshNodeId
import dev.fluxer.mesh.exportMeshEncryptionPublicKey
import dev.fluxer.mesh.importMeshEncryptionPrivateKey
import dev.fluxer.mesh.importMeshEncryptionPublicKey
import dev.fluxer.mesh.importMeshSigningPrivateKey
import dev.fluxer.mesh.importMeshSigningPublicKey
import dev.fluxer.mesh.json.JsonValue
import dev.fluxer.mesh.json.MeshJson
import dev.fluxer.mesh.relay.MeshInboxClient
import dev.fluxer.mesh.relay.MeshRelayResult

class MeshInboxNotificationSender(
    context: Context,
) {
    private val vault = MeshIdentityVault(context.applicationContext)

    fun sendReply(
        userId: String,
        relayUrl: String,
        apiBaseUrl: String,
        authToken: String,
        spaceId: String,
        channelId: String,
        recipientUserIds: List<String>,
        bodyJson: String,
        messageId: String,
        ttlMs: Long = MESH_INBOX_DEFAULT_TTL_MS,
    ): Boolean {
        val normalizedUserId = userId.trim()
        val normalizedRelayUrl = relayUrl.trim()
        if (normalizedUserId.isEmpty() || normalizedRelayUrl.isEmpty()) {
            return false
        }
        return try {
            ensureMeshCryptoProvider()
            val stored = vault.load(normalizedUserId) ?: return false
            val signing = signingIdentity(stored)
            val encryption = encryptionIdentity(stored)
            val body = MeshJson.parse(bodyJson) as? JsonValue.Obj ?: return false
            val recipients =
                buildList {
                    for (recipient in recipientUserIds) {
                        val trimmed = recipient.trim()
                        if (trimmed.isNotEmpty()) add(trimmed)
                    }
                    add(normalizedUserId)
                }.distinct()
            val normalizedBase = apiBaseUrl.trim().trimEnd('/')
            val client =
                MeshInboxClient(
                    identity = signing,
                    encryptionIdentity = encryption,
                    transport = HttpMeshRelayTransport(normalizedBase),
                    baseUrl = normalizedBase,
                )
            val result =
                client.sendMessage(
                    spaceId = spaceId.trim(),
                    channelId = channelId.trim(),
                    recipientUserIds = recipients,
                    body = body,
                    authToken = formatMeshInboxAuthToken(authToken),
                    kind = "message",
                    messageId = messageId.trim(),
                    ttlMs = ttlMs,
                    includeSenderNode = true,
                    allowOfflineTargets = true,
                )
            result is MeshRelayResult.Ok
        } catch (_: Exception) {
            false
        }
    }

    private fun signingIdentity(stored: StoredMeshIdentity): MeshSigningIdentity {
        val publicKey = importMeshSigningPublicKey(stored.signingPublicKey)
        if (deriveMeshNodeId(publicKey) != stored.nodeId) {
            throw MeshCallException("identity_corrupt", "Stored signing identity is invalid")
        }
        val privateKey = importMeshSigningPrivateKey(stored.signingPrivateKey)
        return MeshSigningIdentity(
            nodeId = stored.nodeId,
            publicKey = publicKey,
            privateKey = privateKey,
        )
    }

    private fun encryptionIdentity(stored: StoredMeshIdentity): MeshEncryptionIdentity {
        val publicKey = importMeshEncryptionPublicKey(stored.encryptionPublicKey)
        val privateKey = importMeshEncryptionPrivateKey(stored.encryptionPrivateKey)
        if (exportMeshEncryptionPublicKey(publicKey) != stored.encryptionPublicKey) {
            throw MeshCallException("identity_corrupt", "Stored encryption identity is invalid")
        }
        if (
            exportMeshEncryptionPublicKey(deriveMeshEncryptionPublicKey(privateKey)) !=
            stored.encryptionPublicKey
        ) {
            throw MeshCallException("identity_corrupt", "Stored encryption identity does not match")
        }
        return MeshEncryptionIdentity(
            publicKey = publicKey,
            privateKey = privateKey,
            publicKeyBase64Url = stored.encryptionPublicKey,
            privateKeyBase64Url = stored.encryptionPrivateKey,
        )
    }

    private fun formatMeshInboxAuthToken(token: String): String {
        val trimmed = token.trim()
        val bearer = "Bearer "
        return if (trimmed.startsWith(bearer)) {
            trimmed.substring(bearer.length).trim()
        } else {
            trimmed
        }
    }
}
