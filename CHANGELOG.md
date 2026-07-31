## 1.1.0

* **Stream chapters/segments.** `StreamInfo.segments` exposes the
  `StreamSegment` list (title, start time, URL, preview, channel name)
  for streams that have chapters or song segments.
* **Opt-in related streams.** `getStreamInfo` now accepts
  `includeRelated: true`; `relatedStreams` is empty by default, which
  avoids an extra network request per stream. Use `getRelatedStreams`
  when you only need the rail.
* **Automatic initialization.** `init()` is now optional — the first
  extraction call initializes the native side automatically. `init()`
  remains idempotent and can still be called early.
* **Sliding session TTL.** Active pagination sessions no longer expire
  while you keep paging through them.
* **HTTP 404 mapping.** The native HTTP layer maps 404 responses to
  `NotFoundException` instead of a generic extraction failure.
* **Equatable value models.** All Dart models now extend `Equatable`,
  replacing hand-written `==`/`hashCode` overrides.
* Fixed an example-app crash when a full-width thumbnail used an
  infinite cache size.

## 1.0.0

* **Renamed the package to `yt_extractor`.** The Dart facade is now
  `YtExtractor` (was `NewpipeExtractor`) and the base error type is
  `YtExtractorException` (was `NewpipeExtractorException`). The Android
  plugin is now `YtExtractorPlugin` under `com.yt_extractor`, and the
  MethodChannel is `yt_extractor`.
* Added topics, package metadata and a production README.
* Rebuilt the example app: search with filters and suggestions, kiosk
  browsing, stream pages with `just_audio` playback, channel and playlist
  pages, and infinite scrolling.

## 0.1.0

* Wrap NewPipe Extractor v0.26.4.
* Add typed extraction for streams (audio/video/subtitles/meta/related),
  channels (tabs + content), playlists, comments, kiosks, search and
  suggestions.
* Add paged sessions with `loadMore` / `loadMoreComments`.
* Add typed exceptions mapped from stable native error codes.
* Run every extraction off the main thread on a bounded worker pool.
