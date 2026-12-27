package com.fluxer.mesh

import dev.fluxer.mesh.relay.MeshHttpTransport
import dev.fluxer.mesh.relay.MeshRelayTransport
import dev.fluxer.mesh.relay.MeshRelayTransportResult
import java.net.HttpURLConnection
import java.net.URI

class HttpMeshRelayTransport(
    baseUrl: String,
) : MeshRelayTransport, MeshHttpTransport {
    private val baseUrl = baseUrl.trim().trimEnd('/')

    override fun post(
        path: String,
        body: String,
        headers: Map<String, String>,
    ): MeshRelayTransportResult = request("POST", "$baseUrl$path", headers, body)

    override fun request(
        method: String,
        url: String,
        headers: Map<String, String>,
        body: String?,
    ): MeshRelayTransportResult {
        val connection = URI(url).toURL().openConnection() as HttpURLConnection
        return try {
            connection.requestMethod = method
            connection.connectTimeout = 10_000
            connection.readTimeout = 20_000
            connection.setRequestProperty("accept", "application/json")
            headers.forEach { (name, value) ->
                connection.setRequestProperty(name, value)
            }
            if (body != null) {
                connection.doOutput = true
                val bytes = body.toByteArray(Charsets.UTF_8)
                connection.setFixedLengthStreamingMode(bytes.size)
                connection.outputStream.use { stream ->
                    stream.write(bytes)
                }
            }
            val status = connection.responseCode
            val stream = if (status in 200..299) connection.inputStream else connection.errorStream
            val responseBody =
                stream?.bufferedReader(Charsets.UTF_8)?.use { reader ->
                    reader.readText()
                } ?: ""
            MeshRelayTransportResult.Response(status, responseBody)
        } finally {
            connection.disconnect()
        }
    }
}
