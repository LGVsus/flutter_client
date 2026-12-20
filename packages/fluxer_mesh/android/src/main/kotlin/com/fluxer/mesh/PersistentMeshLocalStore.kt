package com.fluxer.mesh

import android.content.Context
import android.database.Cursor
import android.database.sqlite.SQLiteDatabase
import dev.fluxer.mesh.SignedMeshEvent
import dev.fluxer.mesh.exportMeshSigningPublicKey
import dev.fluxer.mesh.importMeshSigningPublicKey
import dev.fluxer.mesh.json.JsonValue
import dev.fluxer.mesh.json.MeshJson
import dev.fluxer.mesh.meshEventToJson
import dev.fluxer.mesh.parseMeshEvent
import dev.fluxer.mesh.sha256Hex
import dev.fluxer.mesh.sync.InMemoryMeshLocalStore
import dev.fluxer.mesh.sync.MeshGroup
import dev.fluxer.mesh.sync.MeshInboxEntry
import dev.fluxer.mesh.sync.MeshIngestResult
import dev.fluxer.mesh.sync.MeshIngestStatus
import dev.fluxer.mesh.sync.MeshLocalStore
import dev.fluxer.mesh.sync.MeshMessage
import dev.fluxer.mesh.sync.MeshOutboxEntry
import java.io.File
import java.security.PublicKey

internal class PersistentMeshLocalStore private constructor(
    private val database: SQLiteDatabase,
    private val cipher: MeshStoreCipher,
) : MeshLocalStore {
    private var memory = InMemoryMeshLocalStore()
    private var closed = false

    override fun putSpaceKey(spaceId: String, epoch: Long, groupKey: ByteArray) =
        mutate {
            memory.putSpaceKey(spaceId, epoch, groupKey)
            database.execSQL(
                "INSERT OR REPLACE INTO space_keys (space_id, epoch, key_ciphertext) VALUES (?, ?, ?)",
                arrayOf<Any>(spaceId, epoch, cipher.encryptBytes(groupKey)),
            )
        }

    override fun getSpaceKey(spaceId: String, epoch: Long): ByteArray? =
        memory.getSpaceKey(spaceId, epoch)

    override fun latestSpaceEpoch(spaceId: String): Long? =
        memory.latestSpaceEpoch(spaceId)

    override fun putKnownNode(nodeId: String, publicKey: PublicKey) =
        mutate {
            memory.putKnownNode(nodeId, publicKey)
            database.execSQL(
                "INSERT OR REPLACE INTO known_nodes (node_id, public_key) VALUES (?, ?)",
                arrayOf<Any>(nodeId, exportMeshSigningPublicKey(publicKey)),
            )
        }

    override fun getKnownNodePublicKey(nodeId: String): PublicKey? =
        memory.getKnownNodePublicKey(nodeId)

    override fun listKnownNodeIds(): List<String> = memory.listKnownNodeIds()

    override fun lastLocalEvent(origin: String): SignedMeshEvent? =
        memory.lastLocalEvent(origin)

    override fun appendLocalEvent(event: SignedMeshEvent, content: JsonValue.Obj): MeshIngestResult =
        mutate {
            val result = memory.appendLocalEvent(event, content)
            if (result.status != MeshIngestStatus.DUPLICATE) {
                transaction {
                    insertEvent(event, content)
                    database.execSQL(
                        "INSERT OR REPLACE INTO outbox (event_id, attempts, next_attempt_at_ms) VALUES (?, 0, 0)",
                        arrayOf<Any>(event.eventId),
                    )
                }
                purgeAfterDelete(content)
            }
            result
        }

    override fun listOutbox(limit: Int): List<MeshOutboxEntry> = memory.listOutbox(limit)

    override fun outboxSize(): Int = memory.outboxSize()

    override fun recordOutboxFailure(eventId: String, attempts: Int, nextAttemptAtMs: Long) =
        mutate {
            memory.recordOutboxFailure(eventId, attempts, nextAttemptAtMs)
            database.execSQL(
                "UPDATE outbox SET attempts = ?, next_attempt_at_ms = ? WHERE event_id = ?",
                arrayOf<Any>(attempts, nextAttemptAtMs, eventId),
            )
        }

    override fun resetOutboxRetry(eventId: String): Boolean =
        mutate {
            val changed = memory.resetOutboxRetry(eventId)
            if (changed) {
                database.execSQL(
                    "UPDATE outbox SET attempts = 0, next_attempt_at_ms = 0 WHERE event_id = ?",
                    arrayOf<Any>(eventId),
                )
            }
            changed
        }

    override fun removeOutbox(eventId: String) =
        mutate {
            memory.removeOutbox(eventId)
            database.execSQL(
                "DELETE FROM outbox WHERE event_id = ?",
                arrayOf<Any>(eventId),
            )
        }

    override fun putInboxEvent(event: SignedMeshEvent, envelopeJson: String) =
        mutate {
            memory.putInboxEvent(event, envelopeJson)
            database.execSQL(
                "INSERT OR IGNORE INTO inbox (event_id, envelope_ciphertext) VALUES (?, ?)",
                arrayOf<Any>(event.eventId, cipher.encryptText(envelopeJson)),
            )
        }

    override fun listInboxEvents(limit: Int): List<MeshInboxEntry> = memory.listInboxEvents(limit)

    override fun removeInboxEvent(eventId: String) =
        mutate {
            memory.removeInboxEvent(eventId)
            database.execSQL(
                "DELETE FROM inbox WHERE event_id = ?",
                arrayOf<Any>(eventId),
            )
        }

    override fun inboxSize(): Int = memory.inboxSize()

    override fun ingestRemoteEvent(event: SignedMeshEvent, content: JsonValue.Obj): MeshIngestResult =
        mutate {
            val result = memory.ingestRemoteEvent(event, content)
            if (result.status != MeshIngestStatus.DUPLICATE) {
                insertEvent(event, content)
                purgeAfterDelete(content)
            }
            result
        }

    override fun getCursor(origin: String): Long = memory.getCursor(origin)

    override fun setCursor(origin: String, seq: Long) =
        mutate {
            memory.setCursor(origin, seq)
            database.execSQL(
                "INSERT OR REPLACE INTO cursors (origin, seq) VALUES (?, ?)",
                arrayOf<Any>(origin, seq),
            )
        }

    override fun getMessage(eventId: String): MeshMessage? = memory.getMessage(eventId)

    override fun listMessages(spaceId: String): List<MeshMessage> = memory.listMessages(spaceId)

    override fun attachmentReceivedChunks(messageEventId: String, attachmentId: String): Int =
        memory.attachmentReceivedChunks(messageEventId, attachmentId)

    override fun getAttachmentData(messageEventId: String, attachmentId: String): ByteArray? =
        memory.getAttachmentData(messageEventId, attachmentId)

    override fun putAttachmentChunk(
        messageEventId: String,
        attachmentId: String,
        index: Int,
        data: ByteArray,
    ): Boolean =
        mutate {
            val stored = memory.putAttachmentChunk(messageEventId, attachmentId, index, data)
            if (stored) {
                database.execSQL(
                    "INSERT OR IGNORE INTO attachment_chunks " +
                        "(message_event_id, attachment_id, chunk_index, data_ciphertext) " +
                        "VALUES (?, ?, ?, ?)",
                    arrayOf<Any>(messageEventId, attachmentId, index, cipher.encryptBytes(data)),
                )
            }
            stored
        }

    override fun getAttachmentChunk(
        messageEventId: String,
        attachmentId: String,
        index: Int,
    ): ByteArray? = memory.getAttachmentChunk(messageEventId, attachmentId, index)

    override fun clearAttachmentChunks(messageEventId: String, attachmentId: String) =
        mutate {
            memory.clearAttachmentChunks(messageEventId, attachmentId)
            database.execSQL(
                "DELETE FROM attachment_chunks WHERE message_event_id = ? AND attachment_id = ?",
                arrayOf<Any>(messageEventId, attachmentId),
            )
            database.execSQL(
                "DELETE FROM attachment_seeding WHERE message_event_id = ? AND attachment_id = ?",
                arrayOf<Any>(messageEventId, attachmentId),
            )
        }

    override fun setAttachmentSeeding(
        messageEventId: String,
        attachmentId: String,
        seeding: Boolean,
    ) =
        mutate {
            memory.setAttachmentSeeding(messageEventId, attachmentId, seeding)
            if (seeding) {
                database.execSQL(
                    "INSERT OR IGNORE INTO attachment_seeding (message_event_id, attachment_id) VALUES (?, ?)",
                    arrayOf<Any>(messageEventId, attachmentId),
                )
            } else {
                database.execSQL(
                    "DELETE FROM attachment_seeding WHERE message_event_id = ? AND attachment_id = ?",
                    arrayOf<Any>(messageEventId, attachmentId),
                )
            }
        }

    override fun isAttachmentSeeding(messageEventId: String, attachmentId: String): Boolean =
        memory.isAttachmentSeeding(messageEventId, attachmentId)

    override fun getGroup(spaceId: String): MeshGroup? = memory.getGroup(spaceId)

    override fun listGroups(): List<MeshGroup> = memory.listGroups()

    override fun listEvents(): List<SignedMeshEvent> = memory.listEvents()

    override fun close() {
        if (closed) return
        closed = true
        database.close()
    }

    private inline fun <T> mutate(block: () -> T): T {
        check(!closed) { "Mesh store is closed" }
        try {
            return block()
        } catch (error: Exception) {
            try {
                reloadFromDatabase()
            } catch (reloadError: Exception) {
                error.addSuppressed(reloadError)
            }
            throw error
        }
    }

    private inline fun <T> transaction(block: () -> T): T {
        database.beginTransaction()
        try {
            val result = block()
            database.setTransactionSuccessful()
            return result
        } finally {
            database.endTransaction()
        }
    }

    private fun insertEvent(event: SignedMeshEvent, content: JsonValue.Obj) {
        database.execSQL(
            "INSERT INTO events (event_id, origin, seq, event_ciphertext, content_ciphertext) " +
                "VALUES (?, ?, ?, ?, ?)",
            arrayOf<Any>(
                event.eventId,
                event.origin,
                event.seq,
                cipher.encryptText(MeshJson.canonical(meshEventToJson(event))),
                cipher.encryptText(MeshJson.canonical(content)),
            ),
        )
    }

    private fun purgeAfterDelete(content: JsonValue.Obj) {
        if ((content.values["type"] as? JsonValue.Str)?.value == "message.delete") {
            purgeDeletedAttachmentData(memory)
        }
    }

    /** Drops stored attachment bytes whose message is unknown or deleted. */
    private fun purgeDeletedAttachmentData(source: InMemoryMeshLocalStore) {
        val stale = mutableListOf<String>()
        database.rawQuery(
            "SELECT DISTINCT message_event_id FROM attachment_chunks",
            null,
        ).use { cursor ->
            while (cursor.moveToNext()) {
                val id = cursor.requiredString(0)
                val message = source.getMessage(id)
                if (message == null || message.isDeleted) stale += id
            }
        }
        for (id in stale) {
            database.execSQL(
                "DELETE FROM attachment_chunks WHERE message_event_id = ?",
                arrayOf<Any>(id),
            )
            database.execSQL(
                "DELETE FROM attachment_seeding WHERE message_event_id = ?",
                arrayOf<Any>(id),
            )
        }
    }

    private fun reloadFromDatabase() {
        val reloaded = InMemoryMeshLocalStore()
        loadInto(reloaded)
        memory = reloaded
    }

    private fun loadInto(target: InMemoryMeshLocalStore) {
        database.rawQuery("SELECT node_id, public_key FROM known_nodes", null).use { cursor ->
            while (cursor.moveToNext()) {
                target.putKnownNode(
                    cursor.requiredString(0),
                    importMeshSigningPublicKey(cursor.requiredString(1)),
                )
            }
        }
        database.rawQuery(
            "SELECT space_id, epoch, key_ciphertext FROM space_keys",
            null,
        ).use { cursor ->
            while (cursor.moveToNext()) {
                target.putSpaceKey(
                    cursor.requiredString(0),
                    cursor.getLong(1),
                    cipher.decryptBytes(cursor.requiredString(2)),
                )
            }
        }
        database.rawQuery(
            "SELECT event_ciphertext, content_ciphertext FROM events ORDER BY rowid ASC",
            null,
        ).use { cursor ->
            while (cursor.moveToNext()) {
                val event = parseMeshEvent(
                    MeshJson.parse(cipher.decryptText(cursor.requiredString(0))),
                )
                val content = MeshJson.parse(cipher.decryptText(cursor.requiredString(1))) as? JsonValue.Obj
                    ?: throw MeshCallException(
                        "store_corrupt",
                        "Stored mesh event content is not an object",
                    )
                target.restoreEvent(event, content)
            }
        }
        database.rawQuery(
            "SELECT event_id, attempts, next_attempt_at_ms FROM outbox ORDER BY rowid ASC",
            null,
        ).use { cursor ->
            while (cursor.moveToNext()) {
                target.restoreOutboxState(
                    cursor.requiredString(0),
                    cursor.getInt(1),
                    cursor.getLong(2),
                )
            }
        }
        database.rawQuery(
            "SELECT envelope_ciphertext FROM inbox",
            null,
        ).use { cursor ->
            while (cursor.moveToNext()) {
                val envelope = cipher.decryptText(cursor.requiredString(0))
                val event = parseMeshEvent(MeshJson.parse(envelope))
                target.putInboxEvent(event, envelope)
            }
        }
        database.rawQuery("SELECT origin, seq FROM cursors", null).use { cursor ->
            while (cursor.moveToNext()) {
                target.setCursor(cursor.requiredString(0), cursor.getLong(1))
            }
        }
        purgeDeletedAttachmentData(target)
        database.rawQuery(
            "SELECT message_event_id, attachment_id, chunk_index, data_ciphertext " +
                "FROM attachment_chunks ORDER BY rowid ASC",
            null,
        ).use { cursor ->
            while (cursor.moveToNext()) {
                target.putAttachmentChunk(
                    cursor.requiredString(0),
                    cursor.requiredString(1),
                    cursor.getInt(2),
                    cipher.decryptBytes(cursor.requiredString(3)),
                )
            }
        }
        database.rawQuery(
            "SELECT message_event_id, attachment_id FROM attachment_seeding",
            null,
        ).use { cursor ->
            while (cursor.moveToNext()) {
                target.setAttachmentSeeding(cursor.requiredString(0), cursor.requiredString(1), true)
            }
        }
    }

    private fun initializeSchema() {
        val version = database.version
        if (version == SCHEMA_VERSION) return
        if (version == 1) {
            // v1 -> v2: content plane (attachment bytes and seeding state, outside the relay).
            transaction {
                createContentPlaneTables()
                database.version = SCHEMA_VERSION
            }
            return
        }
        if (version != 0) {
            throw MeshCallException(
                "store_unsupported",
                "Unsupported mesh store version $version",
            )
        }
        transaction {
            database.execSQL(
                "CREATE TABLE space_keys (" +
                    "space_id TEXT NOT NULL, " +
                    "epoch INTEGER NOT NULL, " +
                    "key_ciphertext TEXT NOT NULL, " +
                    "PRIMARY KEY (space_id, epoch)" +
                    ")",
            )
            database.execSQL(
                "CREATE TABLE known_nodes (" +
                    "node_id TEXT NOT NULL PRIMARY KEY, " +
                    "public_key TEXT NOT NULL" +
                    ")",
            )
            database.execSQL(
                "CREATE TABLE events (" +
                    "event_id TEXT NOT NULL PRIMARY KEY, " +
                    "origin TEXT NOT NULL, " +
                    "seq INTEGER NOT NULL, " +
                    "event_ciphertext TEXT NOT NULL, " +
                    "content_ciphertext TEXT NOT NULL, " +
                    "UNIQUE (origin, seq)" +
                    ")",
            )
            database.execSQL(
                "CREATE TABLE outbox (" +
                    "event_id TEXT NOT NULL PRIMARY KEY, " +
                    "attempts INTEGER NOT NULL, " +
                    "next_attempt_at_ms INTEGER NOT NULL" +
                    ")",
            )
            database.execSQL(
                "CREATE TABLE inbox (" +
                    "event_id TEXT NOT NULL PRIMARY KEY, " +
                    "envelope_ciphertext TEXT NOT NULL" +
                    ")",
            )
            database.execSQL(
                "CREATE TABLE cursors (" +
                    "origin TEXT NOT NULL PRIMARY KEY, " +
                    "seq INTEGER NOT NULL" +
                    ")",
            )
            createContentPlaneTables()
            database.version = SCHEMA_VERSION
        }
    }

    private fun createContentPlaneTables() {
        database.execSQL(
            "CREATE TABLE attachment_chunks (" +
                "message_event_id TEXT NOT NULL, " +
                "attachment_id TEXT NOT NULL, " +
                "chunk_index INTEGER NOT NULL, " +
                "data_ciphertext TEXT NOT NULL, " +
                "PRIMARY KEY (message_event_id, attachment_id, chunk_index)" +
                ")",
        )
        database.execSQL(
            "CREATE TABLE attachment_seeding (" +
                "message_event_id TEXT NOT NULL, " +
                "attachment_id TEXT NOT NULL, " +
                "PRIMARY KEY (message_event_id, attachment_id)" +
                ")",
        )
    }

    private fun Cursor.requiredString(columnIndex: Int): String =
        getString(columnIndex)
            ?: throw MeshCallException(
                "store_corrupt",
                "Missing mesh store text column $columnIndex",
            )

    companion object {
        fun open(context: Context, userId: String): PersistentMeshLocalStore {
            val userDirectory = File(
                context.noBackupFilesDir,
                "mesh/${sha256Hex(userId).take(32)}",
            )
            if (!userDirectory.isDirectory && !userDirectory.mkdirs()) {
                throw MeshCallException(
                    "store_unavailable",
                    "Could not create the mesh store directory",
                )
            }
            val database = try {
                SQLiteDatabase.openOrCreateDatabase(
                    File(userDirectory, DATABASE_NAME),
                    null,
                )
            } catch (error: Exception) {
                throw MeshCallException(
                    "store_unavailable",
                    error.message ?: "Could not open the mesh store",
                )
            }
            val store = PersistentMeshLocalStore(
                database = database,
                cipher = MeshStoreCipher(KEY_ALIAS),
            )
            try {
                store.initializeSchema()
                store.reloadFromDatabase()
                return store
            } catch (error: Exception) {
                database.close()
                if (error is MeshCallException) throw error
                throw MeshCallException(
                    "store_corrupt",
                    error.message ?: "Could not open the mesh store",
                )
            }
        }

        private const val DATABASE_NAME = "mesh.db"
        private const val KEY_ALIAS = "fluxer_mesh_store_v1"
        private const val SCHEMA_VERSION = 2
    }
}
