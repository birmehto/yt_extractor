package com.yt_extractor

import org.schabi.newpipe.extractor.InfoItem
import org.schabi.newpipe.extractor.ListExtractor
import org.schabi.newpipe.extractor.NewPipe
import org.schabi.newpipe.extractor.Page
import org.schabi.newpipe.extractor.ServiceList
import org.schabi.newpipe.extractor.StreamingService
import org.schabi.newpipe.extractor.channel.tabs.ChannelTabExtractor
import org.schabi.newpipe.extractor.comments.CommentsExtractor
import org.schabi.newpipe.extractor.kiosk.KioskExtractor
import org.schabi.newpipe.extractor.playlist.PlaylistExtractor
import org.schabi.newpipe.extractor.search.SearchExtractor

/** Orchestrates extraction for every plugin method. */
internal object ExtractorWorkers {

    // ---------------------------------------------------------------- services

    fun serviceInfo(url: String): Map<String, Any?> {
        val service = serviceFor(url)
        return mapOf(
            "id" to service.serviceId,
            "name" to service.serviceInfo.name,
            "url" to url
        )
    }

    fun services(): List<Map<String, Any?>> =
        ServiceList.all().map {
            mapOf(
                "id" to it.serviceId,
                "name" to it.serviceInfo.name,
                "url" to ""
            )
        }

    // ------------------------------------------------------------- stream info

    fun streamInfo(url: String, includeRelated: Boolean = false): Map<String, Any?> {
        val extractor = serviceFor(url).getStreamExtractor(url)
        extractor.fetchPage()
        return mapOf(
            "id" to extractor.id,
            "name" to safeString { extractor.name },
            "originalUrl" to extractor.originalUrl,
            "url" to extractor.url,
            "uploaderName" to safeString { extractor.uploaderName },
            "uploaderUrl" to safeString { extractor.uploaderUrl },
            "uploaderAvatarUrl" to safeString { extractor.uploaderAvatars.firstOrNull()?.url },
            "duration" to safeLong { extractor.length },
            "viewCount" to safeLong { extractor.viewCount },
            "likeCount" to safeLong { extractor.likeCount },
            "dislikeCount" to safeLong { extractor.dislikeCount },
            "category" to safeString { extractor.category },
            "licence" to safeString { extractor.licence },
            "description" to safeString { extractor.description?.content },
            "tags" to safeList { extractor.tags },
            "thumbnails" to safeList { extractor.thumbnails.map { ExtractorSerializers.image(it) } },
            "streamType" to safeString { extractor.streamType.name },
            "audioStreams" to safeList { extractor.audioStreams.map { ExtractorSerializers.audioStream(it) } },
            "videoStreams" to safeList { extractor.videoStreams.map { ExtractorSerializers.videoStream(it) } },
            "videoOnlyStreams" to safeList { extractor.videoOnlyStreams.map { ExtractorSerializers.videoStream(it) } },
            "subtitles" to safeList { extractor.subtitlesDefault.map { ExtractorSerializers.subtitles(it) } },
            "hlsUrl" to safeString { extractor.hlsUrl },
            "dashMpdUrl" to safeString { extractor.dashMpdUrl },
            "isShortForm" to safeBoolean { extractor.isShortFormContent },
            "uploadDate" to safeNullableLong { extractor.uploadDate?.instant?.toEpochMilli() },
            "textualUploadDate" to safeString { extractor.textualUploadDate },
            "ageLimit" to safeInt { extractor.ageLimit },
            "metaInfo" to safeList { extractor.metaInfo.map { ExtractorSerializers.metaInfo(it) } },
            "segments" to safeList { extractor.streamSegments.map { ExtractorSerializers.streamSegment(it) } },
            "relatedStreams" to if (includeRelated) {
                safeList {
                    extractor.relatedItems?.items?.map { ExtractorSerializers.infoItem(it) }
                        ?: emptyList()
                }
            } else {
                emptyList()
            }
        )
    }

    fun relatedStreams(url: String): List<Map<String, Any?>> {
        val extractor = serviceFor(url).getStreamExtractor(url)
        extractor.fetchPage()
        return safe(
            { extractor.relatedItems?.items?.map { ExtractorSerializers.infoItem(it) } ?: emptyList() },
            emptyList()
        )
    }

    // ------------------------------------------------------------------- search

    fun startSearch(
        sessions: ExtractorSessions,
        query: String,
        filter: String?,
        serviceId: Int?
    ): Map<String, Any?> {
        val service = serviceForId(serviceId)
        val filters = filter?.takeIf { it.isNotBlank() }?.let { listOf(it) } ?: emptyList()
        val queryHandler = service.searchQHFactory.fromQuery(query, filters, "")
        val extractor = service.getSearchExtractor(queryHandler)
        extractor.fetchPage()
        return initialPage(
            sessions,
            extractor,
            SessionKind.SEARCH,
            extractor.initialPage,
            ExtractorSerializers::infoItem
        )
    }

    fun suggestions(query: String): List<String> =
        ServiceList.YouTube.suggestionExtractor.suggestionList(query)

    // ---------------------------------------------------------------- comments

    fun startComments(sessions: ExtractorSessions, url: String): Map<String, Any?> {
        val extractor = serviceFor(url).getCommentsExtractor(url)
        extractor.fetchPage()
        return initialPage(
            sessions,
            extractor,
            SessionKind.COMMENTS,
            extractor.initialPage,
            ExtractorSerializers::comment
        )
    }

    // ---------------------------------------------------------------- channels

    fun channelInfo(sessions: ExtractorSessions, url: String): Map<String, Any?> {
        val service = serviceFor(url)
        val extractor = service.getChannelExtractor(url)
        extractor.fetchPage()

        val base = mapOf(
            "name" to safeString { extractor.name },
            "url" to extractor.url,
            "description" to safeString { extractor.description },
            "subscriberCount" to safeLong { extractor.subscriberCount },
            "verified" to safeBoolean { extractor.isVerified },
            "avatars" to safeList { extractor.avatars.map { ExtractorSerializers.image(it) } },
            "banners" to safeList { extractor.banners.map { ExtractorSerializers.image(it) } },
            "feedUrl" to safeNullableString { extractor.feedUrl },
            "tabs" to safeList { extractor.tabs.map { ExtractorSerializers.channelTab(it) } }
        )

        val firstTab = safe({ extractor.tabs.firstOrNull() }, null)
        if (firstTab == null) return base + emptyPage()
        return try {
            val tabExtractor = service.getChannelTabExtractor(firstTab)
            tabExtractor.fetchPage()
            base + initialPage(
                sessions,
                tabExtractor,
                SessionKind.CHANNEL_TAB,
                tabExtractor.initialPage,
                ExtractorSerializers::infoItem
            )
        } catch (e: Exception) {
            base + emptyPage()
        }
    }

    fun channelTabs(url: String): List<Map<String, Any?>> {
        val extractor = serviceFor(url).getChannelExtractor(url)
        extractor.fetchPage()
        return extractor.tabs.map { ExtractorSerializers.channelTab(it) }
    }

    fun channelTab(sessions: ExtractorSessions, url: String): Map<String, Any?> {
        val service = serviceFor(url)
        val linkHandler = service.channelTabLHFactory.fromUrl(url)
        val extractor = service.getChannelTabExtractor(linkHandler)
        extractor.fetchPage()
        return initialPage(
            sessions,
            extractor,
            SessionKind.CHANNEL_TAB,
            extractor.initialPage,
            ExtractorSerializers::infoItem
        )
    }

    // ---------------------------------------------------------------- playlists

    fun playlistInfo(sessions: ExtractorSessions, url: String): Map<String, Any?> {
        val extractor = serviceFor(url).getPlaylistExtractor(url)
        extractor.fetchPage()
        val page = extractor.initialPage
        return mapOf(
            "name" to safeString { extractor.name },
            "url" to extractor.url,
            "uploaderName" to safeString { extractor.uploaderName },
            "uploaderAvatar" to safeString { extractor.uploaderAvatars.firstOrNull()?.url },
            "streamCount" to safeLong { extractor.streamCount },
            "description" to safeString { extractor.description?.content },
            "thumbnails" to safeList { extractor.thumbnails.map { ExtractorSerializers.image(it) } },
            "sessionId" to sessions.register(extractor, SessionKind.PLAYLIST, page.nextPage),
            "items" to page.items.map { ExtractorSerializers.infoItem(it) },
            "hasNext" to (page.nextPage != null)
        )
    }

    // ------------------------------------------------------------------- kiosks

    fun kiosks(serviceId: Int?): List<Map<String, Any?>> {
        val kioskList = serviceForId(serviceId).kioskList
        return kioskList.getAvailableKiosks().mapNotNull { id ->
            try {
                val extractor = kioskList.getExtractorById(id, Page(""))
                mapOf("id" to id, "name" to safeString { extractor.name }.ifEmpty { id })
            } catch (e: Exception) {
                null
            }
        }
    }

    fun startKiosk(
        sessions: ExtractorSessions,
        kioskId: String?,
        serviceId: Int?
    ): Map<String, Any?> {
        val kioskList = serviceForId(serviceId).kioskList
        val extractor = kioskId?.takeIf { it.isNotBlank() }
            ?.let { kioskList.getExtractorById(it, Page("")) }
            ?: kioskList.defaultKioskExtractor
        extractor.fetchPage()
        return initialPage(
            sessions,
            extractor,
            SessionKind.KIOSK,
            extractor.initialPage,
            ExtractorSerializers::infoItem
        )
    }

    // ----------------------------------------------------------------- sessions

    fun loadMore(sessions: ExtractorSessions, sessionId: String): Map<String, Any?> {
        val session = sessions.requireInfoSession(sessionId)
        val next = session.nextPage
            ?: throw IllegalStateException("No more pages available")
        val page = when (val ex = session.extractor) {
            is SearchExtractor -> ex.getPage(next)
            is ChannelTabExtractor -> ex.getPage(next)
            is PlaylistExtractor -> ex.getPage(next)
            is KioskExtractor<*> -> ex.getPage(next)
            else -> throw IllegalStateException("Unsupported session type")
        }
        return nextPage(session, page, ExtractorSerializers::infoItem)
    }

    fun loadMoreComments(sessions: ExtractorSessions, sessionId: String): Map<String, Any?> {
        val session = sessions.requireCommentsSession(sessionId)
        val next = session.nextPage
            ?: throw IllegalStateException("No more pages available")
        val page = (session.extractor as CommentsExtractor).getPage(next)
        return nextPage(session, page, ExtractorSerializers::comment)
    }
}

// --------------------------------------------------------------------- helpers

/** Resolves the service that handles [url]; fails loudly when unknown. */
internal fun serviceFor(url: String): StreamingService =
    NewPipe.getServiceByUrl(url)

/** Resolves a service by numeric id, defaulting to YouTube when absent. */
internal fun serviceForId(serviceId: Int?): StreamingService =
    if (serviceId == null) ServiceList.YouTube else NewPipe.getService(serviceId)

private fun <T : InfoItem> initialPage(
    sessions: ExtractorSessions,
    extractor: Any,
    kind: SessionKind,
    page: ListExtractor.InfoItemsPage<T>,
    serializer: (T) -> Map<String, Any?>
): Map<String, Any?> {
    val sessionId = sessions.register(extractor, kind, page.nextPage)
    return mapOf(
        "sessionId" to sessionId,
        "items" to page.items.map { serializer(it) },
        "hasNext" to (page.nextPage != null)
    )
}

private fun <T : InfoItem> nextPage(
    session: Session,
    page: ListExtractor.InfoItemsPage<T>,
    serializer: (T) -> Map<String, Any?>
): Map<String, Any?> {
    session.nextPage = page.nextPage
    return mapOf(
        "sessionId" to session.id,
        "items" to page.items.map { serializer(it) },
        "hasNext" to (page.nextPage != null)
    )
}

private fun emptyPage(): Map<String, Any?> = mapOf(
    "sessionId" to "",
    "items" to emptyList<Map<String, Any?>>(),
    "hasNext" to false
)
