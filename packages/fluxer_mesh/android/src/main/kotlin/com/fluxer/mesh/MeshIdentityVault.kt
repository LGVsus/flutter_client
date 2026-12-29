package com.fluxer.mesh

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import dev.fluxer.mesh.exportMeshEncryptionPrivateKey
import dev.fluxer.mesh.exportMeshEncryptionPublicKey
import dev.fluxer.mesh.exportMeshSigningPrivateKey
import dev.fluxer.mesh.exportMeshSigningPublicKey
import dev.fluxer.mesh.generateMeshEncryptionIdentity
import dev.fluxer.mesh.generateMeshSigningIdentity
import dev.fluxer.mesh.json.JsonValue
import dev.fluxer.mesh.json.MeshJson
import dev.fluxer.mesh.sha256Hex
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

data class StoredMeshIdentity(
    val userId: String,
    val nodeId: String,
    val signingPublicKey: String,
    val signingPrivateKey: String,
    val encryptionPublicKey: String,
    val encryptionPrivateKey: String,
)

internal class MeshIdentityVault(
    context: Context,
) {
    private val appContext = context.applicationContext
    private val preferences =
        appContext.getSharedPreferences(PREFERENCES_NAME, Context.MODE_PRIVATE)

    fun load(userId: String): StoredMeshIdentity? {
        val encoded = preferences.getString(preferenceKey(userId), null) ?: return null
        val loaded = decode(encoded) ?: return null
        return loaded.takeIf { it.userId == userId }
    }

    fun loadOrCreate(userId: String): StoredMeshIdentity {
        val key = preferenceKey(userId)
        load(userId)?.let { return it }
        if (preferences.contains(key)) {
            preferences.edit().remove(key).apply()
        }
        val signing = generateMeshSigningIdentity()
        val encryption = generateMeshEncryptionIdentity()
        val stored =
            StoredMeshIdentity(
                userId = userId,
                nodeId = signing.nodeId,
                signingPublicKey = exportMeshSigningPublicKey(signing.publicKey),
                signingPrivateKey = exportMeshSigningPrivateKey(signing.privateKey),
                encryptionPublicKey = encryption.publicKeyBase64Url,
                encryptionPrivateKey = exportMeshEncryptionPrivateKey(encryption.privateKey),
            )
        preferences.edit().putString(key, encode(stored)).apply()
        return stored
    }

    private fun preferenceKey(userId: String): String =
        "identity_${sha256Hex(userId).take(32)}"

    private fun encode(identity: StoredMeshIdentity): String {
        val payload =
            MeshJson.obj(
                "version" to MeshJson.num(FORMAT_VERSION),
                "user_id" to MeshJson.str(identity.userId),
                "node_id" to MeshJson.str(identity.nodeId),
                "signing_public_key" to MeshJson.str(identity.signingPublicKey),
                "signing_private_key" to MeshJson.str(identity.signingPrivateKey),
                "encryption_public_key" to MeshJson.str(identity.encryptionPublicKey),
                "encryption_private_key" to MeshJson.str(identity.encryptionPrivateKey),
            )
        return encrypt(MeshJson.canonical(payload))
    }

    private fun decode(encoded: String): StoredMeshIdentity? {
        return try {
            val value = MeshJson.parse(decrypt(encoded)) as? JsonValue.Obj ?: return null
            if ((value.values["version"] as? JsonValue.Num)?.value != FORMAT_VERSION) return null
            val userId = (value.values["user_id"] as? JsonValue.Str)?.value ?: return null
            val nodeId = (value.values["node_id"] as? JsonValue.Str)?.value ?: return null
            val signingPublicKey =
                (value.values["signing_public_key"] as? JsonValue.Str)?.value ?: return null
            val signingPrivateKey =
                (value.values["signing_private_key"] as? JsonValue.Str)?.value ?: return null
            val encryptionPublicKey =
                (value.values["encryption_public_key"] as? JsonValue.Str)?.value ?: return null
            val encryptionPrivateKey =
                (value.values["encryption_private_key"] as? JsonValue.Str)?.value ?: return null
            StoredMeshIdentity(
                userId = userId,
                nodeId = nodeId,
                signingPublicKey = signingPublicKey,
                signingPrivateKey = signingPrivateKey,
                encryptionPublicKey = encryptionPublicKey,
                encryptionPrivateKey = encryptionPrivateKey,
            )
        } catch (_: Exception) {
            null
        }
    }

    private fun encrypt(plaintext: String): String {
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, getOrCreateSecretKey())
        val encrypted = cipher.doFinal(plaintext.toByteArray(Charsets.UTF_8))
        return Base64.encodeToString(cipher.iv + encrypted, Base64.NO_WRAP)
    }

    private fun decrypt(encoded: String): String {
        val payload = Base64.decode(encoded, Base64.NO_WRAP)
        require(payload.size > GCM_IV_BYTES) { "Encrypted mesh identity is truncated" }
        val iv = payload.copyOfRange(0, GCM_IV_BYTES)
        val ciphertext = payload.copyOfRange(GCM_IV_BYTES, payload.size)
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(
            Cipher.DECRYPT_MODE,
            getOrCreateSecretKey(),
            GCMParameterSpec(GCM_TAG_BITS, iv),
        )
        return String(cipher.doFinal(ciphertext), Charsets.UTF_8)
    }

    private fun getOrCreateSecretKey(): SecretKey {
        val keyStore = KeyStore.getInstance(ANDROID_KEYSTORE).apply { load(null) }
        val existing = keyStore.getKey(KEY_ALIAS, null) as? SecretKey
        if (existing != null) return existing
        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, ANDROID_KEYSTORE)
        generator.init(
            KeyGenParameterSpec.Builder(
                KEY_ALIAS,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
            )
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setRandomizedEncryptionRequired(true)
                .build(),
        )
        return generator.generateKey()
    }

    private companion object {
        const val PREFERENCES_NAME = "fluxer_mesh_vault"
        const val ANDROID_KEYSTORE = "AndroidKeyStore"
        const val KEY_ALIAS = "fluxer_mesh_identity_v1"
        const val TRANSFORMATION = "AES/GCM/NoPadding"
        const val GCM_IV_BYTES = 12
        const val GCM_TAG_BITS = 128
        const val FORMAT_VERSION = 1L
    }
}
