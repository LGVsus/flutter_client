package com.fluxer

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class NotificationReplyTest {
    @Test
    fun buildsTheMessagePost() {
        val request = buildNotificationReplyRequest(
            account = NotificationReplyAccount(
                token = "Bearer session-token",
                apiBaseUrl = "https://api.fluxer.app/v1/",
            ),
            channelId = "channel/1",
            messageId = "message-1",
            content = "hello \"there\"",
            replyMention = true,
        )

        assertEquals(
            "https://api.fluxer.app/v1/channels/channel%2F1/messages",
            request?.url,
        )
        assertEquals("session-token", request?.authorization)
        assertEquals(
            """{"content":"hello \"there\"","message_reference":{"message_id":"message-1"},"allowed_mentions":{"replied_user":true}}""",
            request?.body,
        )
    }

    @Test
    fun respectsAReplyWithoutMention() {
        val request = buildNotificationReplyRequest(
            account = NotificationReplyAccount("token", "https://api.example/v1"),
            channelId = "c",
            messageId = "m",
            content = "hi",
            replyMention = false,
        )

        assertEquals(
            """{"content":"hi","message_reference":{"message_id":"m"},"allowed_mentions":{"replied_user":false}}""",
            request?.body,
        )
    }

    @Test
    fun dispatchPostsTheInputMentionChoice() {
        var posted: NotificationReplyRequest? = null
        NotificationReplyDispatcher(
            accounts = NotificationReplyAccountLookup {
                NotificationReplyAccount("token", "https://api.example/v1")
            },
            poster = NotificationReplyPoster {
                posted = it
                true
            },
            ui = RecordingReplyUi(),
        ).dispatch(sampleInput().copy(replyMention = false))

        assertTrue(posted?.body?.contains(""""replied_user":false""") == true)
    }

    @Test
    fun carriesTheFeaturesHeaderValue() {
        val request = buildNotificationReplyRequest(
            account = NotificationReplyAccount("token", "https://api.example/v1"),
            channelId = "c",
            messageId = "m",
            content = "hi",
            replyMention = true,
            features = "view_channel_members_permission, channel_threads",
        )

        assertEquals("view_channel_members_permission, channel_threads", request?.features)
    }

    @Test
    fun omitsAnEmptyFeaturesValue() {
        val request = buildNotificationReplyRequest(
            account = NotificationReplyAccount("token", "https://api.example/v1"),
            channelId = "c",
            messageId = "m",
            content = "hi",
            replyMention = true,
            features = " ",
        )

        assertNull(request?.features)
    }

    @Test
    fun leavesARawTokenAlone() {
        assertEquals("session-token", replyAuthorizationHeader(" session-token "))
    }

    @Test
    fun successCancelsTheNotification() {
        val ui = RecordingReplyUi()
        val outcome = dispatcher(
            account = NotificationReplyAccount("token", "https://api.example/v1"),
            posted = true,
            ui = ui,
        ).dispatch(sampleInput())

        assertEquals(NotificationReplyOutcome.Sent, outcome)
        assertEquals(42, ui.cancelledId)
        assertEquals("channel:c:m", ui.cancelledTag)
        assertFalse(ui.clearedSending)
        assertFalse(ui.failed)
    }

    @Test
    fun missingAccountDoesNotCancel() {
        val ui = RecordingReplyUi()
        val outcome = dispatcher(account = null, posted = true, ui = ui).dispatch(sampleInput())

        assertEquals(NotificationReplyOutcome.Failed, outcome)
        assertNull(ui.cancelledId)
        assertTrue(ui.clearedSending)
        assertTrue(ui.failed)
    }

    @Test
    fun throwingAccountLookupDoesNotCancel() {
        val ui = RecordingReplyUi()
        val outcome = NotificationReplyDispatcher(
            accounts = NotificationReplyAccountLookup { error("locked") },
            poster = NotificationReplyPoster { true },
            ui = ui,
        ).dispatch(sampleInput())

        assertEquals(NotificationReplyOutcome.Failed, outcome)
        assertNull(ui.cancelledId)
        assertTrue(ui.clearedSending)
        assertTrue(ui.failed)
    }

    @Test
    fun failedPostDoesNotCancel() {
        val ui = RecordingReplyUi()
        val outcome = dispatcher(
            account = NotificationReplyAccount("token", "https://api.example/v1"),
            posted = false,
            ui = ui,
        ).dispatch(sampleInput())

        assertEquals(NotificationReplyOutcome.Failed, outcome)
        assertNull(ui.cancelledId)
        assertTrue(ui.clearedSending)
        assertTrue(ui.failed)
    }

    @Test
    fun blankReplyClearsSendingWithoutAFailure() {
        val ui = RecordingReplyUi()
        val outcome = dispatcher(
            account = NotificationReplyAccount("token", "https://api.example/v1"),
            posted = true,
            ui = ui,
        ).dispatch(sampleInput().copy(text = "  "))

        assertEquals(NotificationReplyOutcome.Skipped, outcome)
        assertNull(ui.cancelledId)
        assertTrue(ui.clearedSending)
        assertFalse(ui.failed)
    }

    @Test
    fun buildsMeshReplyRequestWithReplyReference() {
        val request = buildNotificationReplyMeshRequest(
            account = NotificationReplyAccount(
                token = "Bearer session-token",
                apiBaseUrl = "https://api.fluxer.app/v1/",
            ),
            input = sampleInput().copy(
                channelId = "200000000000000002",
                messageId = "100000000000000001",
                meshContext = sampleMeshContext(),
            ),
            content = "hello \"mesh\"",
        )

        assertEquals("https://api.fluxer.app/v1", request?.apiBaseUrl)
        assertEquals("https://relay.example", request?.relayUrl)
        assertEquals("session-token", request?.authToken)
        assertEquals("user-b", request?.userId)
        assertEquals("sp_channel_200000000000000002", request?.spaceId)
        assertEquals("200000000000000002", request?.channelId)
        assertEquals("900000000000000009", request?.messageId)
        assertEquals(listOf("user-a"), request?.recipientUserIds)
        assertEquals(
            """{"content":"hello \"mesh\"","author":{"id":"user-b","username":"me","discriminator":"0","global_name":null,"avatar":"avatar-1","avatar_color":16711680,"flags":0,"bot":false,"system":false},"flags":0,"message_reference":{"channel_id":"200000000000000002","message_id":"100000000000000001","guild_id":"300000000000000003","type":0}}""",
            request?.body,
        )
    }

    @Test
    fun meshReplyDispatchesThroughMeshPosterOnly() {
        var httpPosted = false
        var meshRequest: NotificationReplyMeshRequest? = null
        val ui = RecordingReplyUi()
        val outcome = NotificationReplyDispatcher(
            accounts = NotificationReplyAccountLookup {
                NotificationReplyAccount("Bearer token", "https://api.example/v1")
            },
            poster = NotificationReplyPoster {
                httpPosted = true
                true
            },
            meshPoster = NotificationReplyMeshPoster {
                meshRequest = it
                true
            },
            ui = ui,
        ).dispatch(sampleInput().copy(meshContext = sampleMeshContext()))

        assertEquals(NotificationReplyOutcome.Sent, outcome)
        assertFalse(httpPosted)
        assertEquals("900000000000000009", meshRequest?.messageId)
        assertEquals(42, ui.cancelledId)
        assertFalse(ui.failed)
    }

    @Test
    fun meshReplyWithoutMeshPosterFailsWithoutHttpFallback() {
        var httpPosted = false
        val ui = RecordingReplyUi()
        val outcome = NotificationReplyDispatcher(
            accounts = NotificationReplyAccountLookup {
                NotificationReplyAccount("token", "https://api.example/v1")
            },
            poster = NotificationReplyPoster {
                httpPosted = true
                true
            },
            ui = ui,
        ).dispatch(sampleInput().copy(meshContext = sampleMeshContext()))

        assertEquals(NotificationReplyOutcome.Failed, outcome)
        assertFalse(httpPosted)
        assertTrue(ui.failed)
        assertNull(ui.cancelledId)
    }

    @Test
    fun parsesMeshContextFromBridgeMap() {
        val mesh =
            notificationReplyMeshContextFromMap(
                mapOf(
                    "relayUrl" to "https://relay.example",
                    "spaceId" to "sp_channel_200000000000000002",
                    "outgoingMessageId" to "900000000000000009",
                    "guildId" to null,
                    "recipientUserIds" to listOf("user-a", "user-a"),
                    "author" to
                        mapOf(
                            "id" to "user-b",
                            "username" to "me",
                            "discriminator" to "0",
                            "globalName" to null,
                            "avatar" to null,
                            "avatarColor" to null,
                            "bot" to false,
                            "system" to true,
                        ),
                ),
            )

        assertEquals("https://relay.example", mesh?.relayUrl)
        assertEquals("900000000000000009", mesh?.outgoingMessageId)
        assertEquals(listOf("user-a"), mesh?.recipientUserIds)
        assertNull(mesh?.guildId)
        assertNull(mesh?.authorAvatarColor)
        assertEquals(true, mesh?.authorSystem)
    }

    @Test
    fun rejectsIncompleteMeshContextMaps() {
        assertNull(
            notificationReplyMeshContextFromMap(
                mapOf(
                    "relayUrl" to "https://relay.example",
                    "spaceId" to "space",
                    "outgoingMessageId" to "message",
                    "recipientUserIds" to emptyList<String>(),
                    "author" to mapOf("id" to "user", "username" to "me", "discriminator" to "0"),
                ),
            ),
        )
    }

    private fun dispatcher(
        account: NotificationReplyAccount?,
        posted: Boolean,
        ui: RecordingReplyUi,
    ): NotificationReplyDispatcher {
        return NotificationReplyDispatcher(
            accounts = NotificationReplyAccountLookup { account },
            poster = NotificationReplyPoster { posted },
            ui = ui,
        )
    }

    private fun sampleInput(): NotificationReplyInput {
        return NotificationReplyInput(
            text = "hello",
            channelId = "c",
            messageId = "m",
            userId = "user-b",
            notificationId = 42,
            tag = "channel:c:m",
            replyMention = true,
        )
    }

    private fun sampleMeshContext(): NotificationReplyMeshContext {
        return NotificationReplyMeshContext(
            relayUrl = "https://relay.example",
            spaceId = "sp_channel_200000000000000002",
            outgoingMessageId = "900000000000000009",
            guildId = "300000000000000003",
            recipientUserIds = listOf("user-a"),
            authorId = "user-b",
            authorUsername = "me",
            authorDiscriminator = "0",
            authorGlobalName = null,
            authorAvatar = "avatar-1",
            authorAvatarColor = 0xFF0000,
            authorBot = false,
            authorSystem = false,
        )
    }
}

private class RecordingReplyUi : NotificationReplyUi {
    var cancelledId: Int? = null
    var cancelledTag: String? = null
    var clearedSending: Boolean = false
    var failed: Boolean = false

    override fun cancel(id: Int, tag: String?) {
        cancelledId = id
        cancelledTag = tag
    }

    override fun clearSending(id: Int, tag: String?) {
        clearedSending = true
    }

    override fun showFailure() {
        failed = true
    }
}
