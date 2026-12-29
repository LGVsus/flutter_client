package com.fluxer

import android.content.Intent

internal const val EXTRA_MESH_RELAY_URL = "fluxer_mesh_relay_url"
internal const val EXTRA_MESH_SPACE_ID = "fluxer_mesh_space_id"
internal const val EXTRA_MESH_OUTGOING_MESSAGE_ID = "fluxer_mesh_outgoing_message_id"
internal const val EXTRA_MESH_GUILD_ID = "fluxer_mesh_guild_id"
internal const val EXTRA_MESH_RECIPIENT_USER_IDS = "fluxer_mesh_recipient_user_ids"
internal const val EXTRA_MESH_AUTHOR_ID = "fluxer_mesh_author_id"
internal const val EXTRA_MESH_AUTHOR_USERNAME = "fluxer_mesh_author_username"
internal const val EXTRA_MESH_AUTHOR_DISCRIMINATOR = "fluxer_mesh_author_discriminator"
internal const val EXTRA_MESH_AUTHOR_GLOBAL_NAME = "fluxer_mesh_author_global_name"
internal const val EXTRA_MESH_AUTHOR_AVATAR = "fluxer_mesh_author_avatar"
internal const val EXTRA_MESH_AUTHOR_AVATAR_COLOR = "fluxer_mesh_author_avatar_color"
internal const val EXTRA_MESH_AUTHOR_BOT = "fluxer_mesh_author_bot"
internal const val EXTRA_MESH_AUTHOR_SYSTEM = "fluxer_mesh_author_system"

internal fun Intent.putMeshContext(mesh: NotificationReplyMeshContext?) {
    if (mesh == null) {
        return
    }
    putExtra(EXTRA_MESH_RELAY_URL, mesh.relayUrl)
    putExtra(EXTRA_MESH_SPACE_ID, mesh.spaceId)
    putExtra(EXTRA_MESH_OUTGOING_MESSAGE_ID, mesh.outgoingMessageId)
    mesh.guildId?.takeIf { it.isNotEmpty() }?.let { putExtra(EXTRA_MESH_GUILD_ID, it) }
    putStringArrayListExtra(EXTRA_MESH_RECIPIENT_USER_IDS, ArrayList(mesh.recipientUserIds))
    putExtra(EXTRA_MESH_AUTHOR_ID, mesh.authorId)
    putExtra(EXTRA_MESH_AUTHOR_USERNAME, mesh.authorUsername)
    putExtra(EXTRA_MESH_AUTHOR_DISCRIMINATOR, mesh.authorDiscriminator)
    mesh.authorGlobalName?.let { putExtra(EXTRA_MESH_AUTHOR_GLOBAL_NAME, it) }
    mesh.authorAvatar?.let { putExtra(EXTRA_MESH_AUTHOR_AVATAR, it) }
    mesh.authorAvatarColor?.let { putExtra(EXTRA_MESH_AUTHOR_AVATAR_COLOR, it) }
    putExtra(EXTRA_MESH_AUTHOR_BOT, mesh.authorBot)
    putExtra(EXTRA_MESH_AUTHOR_SYSTEM, mesh.authorSystem)
}

internal fun notificationReplyMeshContextFromIntent(intent: Intent): NotificationReplyMeshContext? {
    val relayUrl = intent.getStringExtra(EXTRA_MESH_RELAY_URL)?.trim().orEmpty()
    val spaceId = intent.getStringExtra(EXTRA_MESH_SPACE_ID)?.trim().orEmpty()
    val outgoingMessageId = intent.getStringExtra(EXTRA_MESH_OUTGOING_MESSAGE_ID)?.trim().orEmpty()
    val authorId = intent.getStringExtra(EXTRA_MESH_AUTHOR_ID)?.trim().orEmpty()
    val authorUsername = intent.getStringExtra(EXTRA_MESH_AUTHOR_USERNAME).orEmpty()
    val authorDiscriminator = intent.getStringExtra(EXTRA_MESH_AUTHOR_DISCRIMINATOR) ?: return null
    val recipients =
        intent.getStringArrayListExtra(EXTRA_MESH_RECIPIENT_USER_IDS)
            ?.map(String::trim)
            ?.filter(String::isNotEmpty)
            ?.distinct()
            .orEmpty()
    if (
        relayUrl.isEmpty() ||
        spaceId.isEmpty() ||
        outgoingMessageId.isEmpty() ||
        authorId.isEmpty() ||
        authorUsername.isEmpty() ||
        recipients.isEmpty()
    ) {
        return null
    }
    return NotificationReplyMeshContext(
        relayUrl = relayUrl,
        spaceId = spaceId,
        outgoingMessageId = outgoingMessageId,
        guildId = intent.getStringExtra(EXTRA_MESH_GUILD_ID)?.trim()?.takeIf { it.isNotEmpty() },
        recipientUserIds = recipients,
        authorId = authorId,
        authorUsername = authorUsername,
        authorDiscriminator = authorDiscriminator,
        authorGlobalName = intent.getStringExtra(EXTRA_MESH_AUTHOR_GLOBAL_NAME),
        authorAvatar = intent.getStringExtra(EXTRA_MESH_AUTHOR_AVATAR),
        authorAvatarColor =
            if (intent.hasExtra(EXTRA_MESH_AUTHOR_AVATAR_COLOR)) {
                intent.getIntExtra(EXTRA_MESH_AUTHOR_AVATAR_COLOR, 0)
            } else {
                null
            },
        authorBot = intent.getBooleanExtra(EXTRA_MESH_AUTHOR_BOT, false),
        authorSystem = intent.getBooleanExtra(EXTRA_MESH_AUTHOR_SYSTEM, false),
    )
}
