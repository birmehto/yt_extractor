# yt_extractor_example

Demonstrates how to use the `yt_extractor` plugin.

## Features

- **Search** — full-text search with content filters (videos, channels,
  playlists, music…), autocomplete suggestion chips and infinite scrolling.
- **Browse** — pick a service and open its kiosks (Trending, Music, …).
- **Stream** — full metadata, audio playback via `just_audio`, video opened
  in an external player, and a related-videos rail.
- **Channel / Playlist** — header, description, tabs and paginated content.

## Run

```bash
flutter run
```

Requires an Android device/emulator with network access to YouTube.

## Tests

```bash
flutter test          # widget test (channel is mocked)
flutter test integration_test/smoke_test.dart -d <device>
```
