# yt_extractor

A Flutter plugin that wraps the [NewPipe Extractor](https://github.com/TeamNewPipe/NewPipeExtractor)
and exposes it over a platform channel. Extract streams, audio, video,
metadata, search results, comments, channels, playlists and trending content
from YouTube — and other services — **without any API keys**.

All extraction runs on a background worker pool on Android, so the Flutter
UI thread is never blocked.

## Highlights

- No API keys, no OAuth, no scopes.
- Typed models for every resource (`StreamInfo`, `Comment`, `ChannelInfo`,
  `PlaylistInfo`, `KioskInfo`, …).
- Typed exceptions mapped from stable native error codes
  (`ReCaptchaException`, `NetworkException`, `SessionExpiredException`, …).
- Paginated sessions with `loadMore` / `loadMoreComments`.
- Autocomplete suggestions and YouTube Music search filters.

## Content

- [Getting started](getting_started.md) — setup, initialization, first extraction.
- [Errors](errors.md) — the full typed exception reference.
- [Models](models.md) — the shape of every returned model.
- [Limitations](limitations.md) — what this plugin does not do.

## Status

- **Platforms:** Android only (the extractor is a JVM library).
- **Version:** 1.0.0
