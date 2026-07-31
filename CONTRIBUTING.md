# Contributing

Thanks for helping improve `yt_extractor`! This guide keeps the process
smooth for everyone.

## Development setup

1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install)
   (3.24+).
2. Clone the repository and run `flutter pub get` at the root and in
   `example/`.
3. The plugin is Android-only; use an Android emulator or device for
   anything touching the native side.

## Structure

```
lib/
  src/client/            YtExtractor facade — the public API
  src/core/              MethodChannel transport + typed exceptions
  src/data/              ExtractorRepository — wire protocol + parsing
  src/domain/            Models, SearchFilter, PagedResults, map_utils
android/src/main/kotlin/ Kotlin plugin, workers, serializers
example/                 Multi-screen demo app
test/                    Unit tests (mirror lib/ layout)
```

## How the pieces fit

- `lib/src/data/extractor_repository.dart` is the single place that knows
  the native method names and argument maps.
- `lib/src/core/method_channel_client.dart` maps platform error codes to
  typed exceptions — keep `ExtractorErrorCode` and the Dart exceptions in
  sync.
- Native side: `YtExtractorPlugin.kt` (channel + dispatch),
  `ExtractorWorkers.kt` (bounded executor), `ExtractorSerializers.kt`
   (NewPipe model → map), `ExtractorSessions.kt` (pagination state).

## Adding a feature

1. Add the extractor call in `ExtractorSerializers.kt` / a new worker.
2. Expose it as a method in `YtExtractorPlugin.kt`.
3. Add a typed method in `ExtractorRepository`.
4. Add the public method to `YtExtractor` and re-export any new models
   from `lib/yt_extractor.dart`.
5. Unit-test parsing in `test/models_test.dart` and the contract in
   `test/yt_extractor_test.dart`.

## Before opening a PR

```bash
flutter analyze          # must be clean
flutter test             # must be green
cd example && flutter analyze && flutter test
```

Please add tests for new logic, including failure paths. Integration tests
live in `example/integration_test/` and require a device with network
access — they are not part of the standard CI run.

## Coding conventions

- Follow the [official Dart style guide](https://dart.dev/guides/language/effective-dart/style).
- Keep models immutable; add `==` / `hashCode` / `toString`.
- Never commit secrets, tokens or generated build artifacts.
- Prefer typed models over `Map<String, dynamic>` in the public API.

## Changelog

Update `CHANGELOG.md` for any user-visible change. Use the
[Keep a Changelog](https://keepachangelog.com/) format.
