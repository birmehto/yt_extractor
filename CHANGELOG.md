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
