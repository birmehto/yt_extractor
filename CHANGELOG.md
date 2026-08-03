## 0.1.0

* Wrap NewPipe Extractor v0.26.4.
* Add typed extraction for streams (audio/video/subtitles/meta/related),
  channels (tabs + content), playlists, comments, kiosks, search and
  suggestions.
* Add paged sessions with `loadMore` / `loadMoreComments`.
* Add typed exceptions mapped from stable native error codes.
* Run every extraction off the main thread on a bounded worker pool.