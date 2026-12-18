package com.fluxer.mesh

import java.security.Security
import org.bouncycastle.jce.provider.BouncyCastleProvider

private val providerLock = Any()

internal fun ensureMeshCryptoProvider() {
    synchronized(providerLock) {
        val existing = Security.getProvider(BouncyCastleProvider.PROVIDER_NAME)
        if (existing is BouncyCastleProvider) {
            return
        }
        if (existing != null) {
            Security.removeProvider(BouncyCastleProvider.PROVIDER_NAME)
        }
        Security.insertProviderAt(BouncyCastleProvider(), 1)
    }
}
