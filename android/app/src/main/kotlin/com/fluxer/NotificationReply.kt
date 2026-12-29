package com.fluxer

import java.net.URLEncoder

internal const val ACTION_REPLY = "com.fluxer.action.NOTIFICATION_REPLY"
internal const val EXTRA_REPLY_TEXT = "fluxer_reply_text"
internal const val EXTRA_NOTIFICATION_ID = "notification_id"
internal const val EXTRA_NOTIFICATION_TAG = "notification_tag"
internal const val EXTRA_CHANNEL_ID = "channel_id"
internal const val EXTRA_MESSAGE_ID = "message_id"
internal const val EXTRA_USER_ID = "target_user_id"
internal const val EXTRA_FEATURES = "fluxer_features"
internal const val EXTRA_REPLY_MENTION = "fluxer_reply_mention"
internal const val EXTRA_FAILURE_TITLE = "fluxer_failure_title"
internal const val EXTRA_FAILURE_BODY = "fluxer_failure_body"
internal const val FEATURES_HEADER = "X-Fluxer-Features"

internal const val FAILED_REPLY_NOTIFICATION_ID = 900001
internal const val FAILED_REPLY_NOTIFICATION_TAG = "fluxer_reply_failed"
internal const val MESSAGE_NOTIFICATION_CHANNEL_ID = "fluxer_messages"
internal const val PUSH_ACCENT_COLOR = 0xFF4641D9.toInt()

internal data class NotificationReplyAccount(
    val token: String,
    val apiBaseUrl: String,
)

internal fun interface NotificationReplyAccountLookup {
    fun read(userId: String): NotificationReplyAccount?
}

internal data class NotificationReplyRequest(
    val url: String,
    val authorization: String,
    val body: String,
    val features: String? = null,
)

internal data class NotificationReplyMeshContext(
    val relayUrl: String,
    val spaceId: String,
    val outgoingMessageId: String,
    val guildId: String?,
    val recipientUserIds: List<String>,
    val authorId: String,
    val authorUsername: String,
    val authorDiscriminator: String,
    val authorGlobalName: String?,
    val authorAvatar: String?,
    val authorAvatarColor: Int?,
    val authorBot: Boolean,
    val authorSystem: Boolean,
)

internal data class NotificationReplyMeshRequest(
    val relayUrl: String,
    val apiBaseUrl: String,
    val authToken: String,
    val userId: String,
    val spaceId: String,
    val channelId: String,
    val messageId: String,
    val recipientUserIds: List<String>,
    val body: String,
)

internal data class NotificationReplyInput(
    val text: String,
    val channelId: String,
    val messageId: String,
    val userId: String,
    val notificationId: Int,
    val tag: String?,
    val replyMention: Boolean,
    val features: String? = null,
    val meshContext: NotificationReplyMeshContext? = null,
)

internal enum class NotificationReplyOutcome {
    Sent,
    Failed,
    Skipped,
}

internal fun interface NotificationReplyPoster {
    fun post(request: NotificationReplyRequest): Boolean
}

internal fun interface NotificationReplyMeshPoster {
    fun post(request: NotificationReplyMeshRequest): Boolean
}

internal interface NotificationReplyUi {
    fun cancel(id: Int, tag: String?)

    fun clearSending(id: Int, tag: String?)

    fun showFailure()
}

internal fun replyAuthorizationHeader(token: String): String {
    val trimmed = token.trim()
    val bearer = "Bearer "
    if (trimmed.startsWith(bearer)) {
        return trimmed.substring(bearer.length).trim()
    }
    return trimmed
}

internal fun buildNotificationReplyRequest(
    account: NotificationReplyAccount,
    channelId: String,
    messageId: String,
    content: String,
    replyMention: Boolean,
    features: String? = null,
): NotificationReplyRequest? {
    val base = account.apiBaseUrl.trim().trimEnd('/')
    val authorization = replyAuthorizationHeader(account.token)
    if (base.isEmpty() || authorization.isEmpty() || channelId.isEmpty() || messageId.isEmpty()) {
        return null
    }
    return NotificationReplyRequest(
        url = "$base/channels/${pathSegment(channelId)}/messages",
        authorization = authorization,
        body = notificationReplyBody(content, messageId, replyMention),
        features = features?.trim()?.takeIf { it.isNotEmpty() },
    )
}

internal fun pathSegment(value: String): String {
    return URLEncoder.encode(value, Charsets.UTF_8.name()).replace("+", "%20")
}

internal fun notificationReplyBody(
    content: String,
    messageId: String,
    replyMention: Boolean,
): String {
    return "{" +
        "\"content\":${jsonString(content)}," +
        "\"message_reference\":{\"message_id\":${jsonString(messageId)}}," +
        "\"allowed_mentions\":{\"replied_user\":$replyMention}" +
        "}"
}

internal fun notificationReplyMeshContextFromMap(map: Map<*, *>): NotificationReplyMeshContext? {
    val relayUrl = (map["relayUrl"] as? String)?.trim().orEmpty()
    val spaceId = (map["spaceId"] as? String)?.trim().orEmpty()
    val outgoingMessageId = (map["outgoingMessageId"] as? String)?.trim().orEmpty()
    if (relayUrl.isEmpty() || spaceId.isEmpty() || outgoingMessageId.isEmpty()) {
        return null
    }
    val rawRecipients = map["recipientUserIds"] as? List<*> ?: return null
    val recipients =
        rawRecipients.mapNotNull { (it as? String)?.trim()?.takeIf(String::isNotEmpty) }.distinct()
    if (recipients.isEmpty()) {
        return null
    }
    val author = map["author"] as? Map<*, *> ?: return null
    val authorId = (author["id"] as? String)?.trim().orEmpty()
    val username = author["username"] as? String ?: return null
    val discriminator = author["discriminator"] as? String ?: return null
    if (authorId.isEmpty() || username.isEmpty()) {
        return null
    }
    val avatarColor =
        when (val value = author["avatarColor"]) {
            null -> null
            is Number -> value.toInt()
            else -> return null
        }
    return NotificationReplyMeshContext(
        relayUrl = relayUrl,
        spaceId = spaceId,
        outgoingMessageId = outgoingMessageId,
        guildId = (map["guildId"] as? String)?.trim()?.takeIf { it.isNotEmpty() },
        recipientUserIds = recipients,
        authorId = authorId,
        authorUsername = username,
        authorDiscriminator = discriminator,
        authorGlobalName = author["globalName"] as? String,
        authorAvatar = author["avatar"] as? String,
        authorAvatarColor = avatarColor,
        authorBot = author["bot"] as? Boolean ?: false,
        authorSystem = author["system"] as? Boolean ?: false,
    )
}

internal fun buildNotificationReplyMeshRequest(
    account: NotificationReplyAccount,
    input: NotificationReplyInput,
    content: String,
): NotificationReplyMeshRequest? {
    val mesh = input.meshContext ?: return null
    val base = account.apiBaseUrl.trim().trimEnd('/')
    val relayUrl = mesh.relayUrl.trim()
    val authToken = replyAuthorizationHeader(account.token)
    val channelId = input.channelId.trim()
    val referenceMessageId = input.messageId.trim()
    val userId = input.userId.trim()
    if (
        base.isEmpty() ||
        relayUrl.isEmpty() ||
        authToken.isEmpty() ||
        channelId.isEmpty() ||
        referenceMessageId.isEmpty() ||
        userId.isEmpty() ||
        mesh.spaceId.isBlank() ||
        mesh.outgoingMessageId.isBlank() ||
        mesh.recipientUserIds.isEmpty() ||
        mesh.authorId.isBlank() ||
        mesh.authorUsername.isEmpty()
    ) {
        return null
    }
    return NotificationReplyMeshRequest(
        relayUrl = relayUrl,
        apiBaseUrl = base,
        authToken = authToken,
        userId = userId,
        spaceId = mesh.spaceId.trim(),
        channelId = channelId,
        messageId = mesh.outgoingMessageId.trim(),
        recipientUserIds = mesh.recipientUserIds.map(String::trim).filter(String::isNotEmpty).distinct(),
        body = notificationMeshReplyBody(content, channelId, referenceMessageId, mesh),
    )
}

internal fun notificationMeshReplyBody(
    content: String,
    channelId: String,
    referenceMessageId: String,
    mesh: NotificationReplyMeshContext,
): String {
    val author =
        "{" +
            "\"id\":${jsonString(mesh.authorId)}," +
            "\"username\":${jsonString(mesh.authorUsername)}," +
            "\"discriminator\":${jsonString(mesh.authorDiscriminator)}," +
            "\"global_name\":${jsonNullableString(mesh.authorGlobalName)}," +
            "\"avatar\":${jsonNullableString(mesh.authorAvatar)}," +
            "\"avatar_color\":${mesh.authorAvatarColor?.toString() ?: "null"}," +
            "\"flags\":0," +
            "\"bot\":${mesh.authorBot}," +
            "\"system\":${mesh.authorSystem}" +
            "}"
    val guildId = mesh.guildId?.trim().orEmpty()
    val guildField = if (guildId.isEmpty()) "" else ",\"guild_id\":${jsonString(guildId)}"
    return "{" +
        "\"content\":${jsonString(content)}," +
        "\"author\":$author," +
        "\"flags\":0," +
        "\"message_reference\":{\"channel_id\":${jsonString(channelId)}," +
        "\"message_id\":${jsonString(referenceMessageId)}$guildField,\"type\":0}" +
        "}"
}

internal class NotificationReplyDispatcher(
    private val accounts: NotificationReplyAccountLookup,
    private val poster: NotificationReplyPoster,
    private val ui: NotificationReplyUi,
    private val meshPoster: NotificationReplyMeshPoster? = null,
) {
    fun dispatch(input: NotificationReplyInput): NotificationReplyOutcome {
        val content = input.text.trim()
        if (
            content.isEmpty() ||
            input.channelId.isEmpty() ||
            input.messageId.isEmpty() ||
            input.userId.isEmpty()
        ) {
            ui.clearSending(input.notificationId, input.tag)
            return NotificationReplyOutcome.Skipped
        }
        if (!send(input, content)) {
            return fail(input)
        }
        ui.cancel(input.notificationId, input.tag)
        return NotificationReplyOutcome.Sent
    }

    private fun send(input: NotificationReplyInput, content: String): Boolean {
        return try {
            val account = accounts.read(input.userId) ?: return false
            if (input.meshContext != null) {
                val meshPoster = meshPoster ?: return false
                val request = buildNotificationReplyMeshRequest(account, input, content) ?: return false
                meshPoster.post(request)
            } else {
                val request =
                    buildNotificationReplyRequest(
                        account,
                        input.channelId,
                        input.messageId,
                        content,
                        input.replyMention,
                        input.features,
                    ) ?: return false
                poster.post(request)
            }
        } catch (error: Exception) {
            FluxerNativeMeasure.reportHandled(
                error,
                source = "notification_reply",
                context = "send",
            )
            false
        }
    }

    private fun fail(input: NotificationReplyInput): NotificationReplyOutcome {
        ui.clearSending(input.notificationId, input.tag)
        ui.showFailure()
        return NotificationReplyOutcome.Failed
    }
}

private fun jsonNullableString(value: String?): String =
    if (value == null) "null" else jsonString(value)

private fun jsonString(value: String): String {
    val out = StringBuilder(value.length + 2)
    out.append('"')
    for (ch in value) {
        when (ch) {
            '\\' -> out.append("\\\\")
            '"' -> out.append("\\\"")
            '\n' -> out.append("\\n")
            '\r' -> out.append("\\r")
            '\t' -> out.append("\\t")
            else -> {
                if (ch.code < 0x20) {
                    out.append("\\u")
                    out.append(ch.code.toString(16).padStart(4, '0'))
                } else {
                    out.append(ch)
                }
            }
        }
    }
    out.append('"')
    return out.toString()
}
