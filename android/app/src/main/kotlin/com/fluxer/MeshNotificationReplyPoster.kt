package com.fluxer

import android.content.Context
import com.fluxer.mesh.MeshInboxNotificationSender

internal class AndroidNotificationReplyMeshPoster(
    context: Context,
) : NotificationReplyMeshPoster {
    private val sender = MeshInboxNotificationSender(context.applicationContext)

    override fun post(request: NotificationReplyMeshRequest): Boolean {
        return try {
            sender.sendReply(
                userId = request.userId,
                relayUrl = request.relayUrl,
                apiBaseUrl = request.apiBaseUrl,
                authToken = request.authToken,
                spaceId = request.spaceId,
                channelId = request.channelId,
                recipientUserIds = request.recipientUserIds,
                bodyJson = request.body,
                messageId = request.messageId,
            )
        } catch (error: Exception) {
            FluxerNativeMeasure.reportHandled(
                error,
                source = "notification_reply",
                context = "mesh_send",
            )
            false
        }
    }
}
