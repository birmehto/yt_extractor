# Getting started

## Requirements

- Flutter **3.24+**, Dart **3.12+**
- Android **minSdk 24**
- The `INTERNET` permission (already declared by the plugin).
- [Core library desugaring](https://developer.android.com/studio/write/java8-support).
- The JitPack repository for the NewPipe Extractor dependency.

### Android Gradle setup

Add JitPack and desugaring:

```kotlin
// android/build.gradle.kts
allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://jitpack.io") }
    }
}
```

```kotlin
// android/app/build.gradle.kts
android {
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs_nio:2.1.5")
}
```

## Install

```yaml
dependencies:
  yt_extractor: ^1.0.0
```

## Initialize

Create one long-lived `YtExtractor` and call `init()` before anything else.
`init()` is idempotent.

```dart
import 'package:yt_extractor/yt_extractor.dart';

final extractor = YtExtractor();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await extractor.init();

  final info = await extractor.getStreamInfo(
    'https://youtube.com/watch?v=dQw4w9WgXcQ',
  );
  print(info.name);
}
```

## Extracting a stream

`StreamInfo` carries metadata plus every available stream:

```dart
final info = await extractor.getStreamInfo(url);

info.bestAudioStream?.url;    // highest-bitrate audio
info.bestVideoStream?.url;    // highest-resolution video
info.thumbnails;              // List<YtImage>
info.relatedStreams;          // List<SearchItem>
```

Media URLs are signed and expire (~6 hours) — re-extract rather than cache.

## Configuration

```dart
// Raise/lower the per-call timeout (default: 90 seconds).
final extractor = YtExtractor(timeout: const Duration(minutes: 2));
```
