package com.yt_extractor

import org.schabi.newpipe.extractor.Page
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicLong

/**
 * The kind of content a pagination [Session] returns. Used to keep
 * `loadMore` (info items) and `loadMoreComments` (comments) type-safe.
 */
enum class SessionKind {
    SEARCH,
    COMMENTS,
    CHANNEL_TAB,
    PLAYLIST,
    KIOSK
}

/** Thrown when a pagination session is missing or has expired. */
class SessionExpiredException(message: String) : Exception(message)

data class Session(
    val id: String,
    val kind: SessionKind,
    val extractor: Any,
    var nextPage: Page?,
    val createdAt: Long
)

/**
 * Tracks native pagination sessions.
 *
 * Sessions are released explicitly via [remove] (called from Dart
 * `dispose`) or automatically evicted once they expire ([SESSION_TTL_MS])
 * or when the registry grows past [MAX_SESSIONS].
 */
class ExtractorSessions {
    private val sessions = ConcurrentHashMap<String, Session>()
    private val counter = AtomicLong(0)

    fun register(extractor: Any, kind: SessionKind, nextPage: Page?): String {
        evictExpired()
        val id = counter.incrementAndGet().toString()
        sessions[id] = Session(id, kind, extractor, nextPage, System.currentTimeMillis())
        if (sessions.size > MAX_SESSIONS) {
            sessions.values.minByOrNull { it.createdAt }?.let { sessions.remove(it.id) }
        }
        return id
    }

    fun require(sessionId: String): Session {
        val session = sessions[sessionId] ?: throw SessionExpiredException(
            "Session '$sessionId' has expired. Start a new request first."
        )
        // Sliding expiry: an actively paginated session never times out.
        sessions.replace(
            sessionId,
            session.copy(createdAt = System.currentTimeMillis())
        )
        return session
    }

    fun requireInfoSession(sessionId: String): Session {
        val session = require(sessionId)
        if (session.kind == SessionKind.COMMENTS) {
            throw IllegalArgumentException(
                "Session '$sessionId' is a comments session. Use loadMoreComments instead."
            )
        }
        return session
    }

    fun requireCommentsSession(sessionId: String): Session {
        val session = require(sessionId)
        if (session.kind != SessionKind.COMMENTS) {
            throw IllegalArgumentException(
                "Session '$sessionId' is not a comments session."
            )
        }
        return session
    }

    fun remove(sessionId: String) {
        sessions.remove(sessionId)
    }

    fun clear() {
        sessions.clear()
    }

    private fun evictExpired() {
        val cutoff = System.currentTimeMillis() - SESSION_TTL_MS
        sessions.entries.removeIf { it.value.createdAt < cutoff }
    }

    companion object {
        private const val SESSION_TTL_MS = 30 * 60 * 1000L
        private const val MAX_SESSIONS = 100
    }
}
