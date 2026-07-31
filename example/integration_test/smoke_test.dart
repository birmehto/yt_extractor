import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:yt_extractor/yt_extractor.dart';

/// End-to-end smoke test against the real native plugin on a device.
///
/// Requires network access to YouTube. Extraction can be flaky under
/// captcha/rate limiting, so assertions only require the plugin to answer
/// with the right *shapes*, not with specific content.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final extractor = YtExtractor(timeout: const Duration(seconds: 30));

  test('init + services round-trip', () async {
    await extractor.init();

    final service = await extractor.getServiceByUrl(
      'https://youtube.com/watch?v=dQw4w9WgXcQ',
    );
    expect(service.id, greaterThanOrEqualTo(0));
    expect(service.name, isNotEmpty);

    final services = await extractor.getServices();
    expect(services, isNotEmpty);
  });

  test('search + suggestions round-trip', () async {
    await extractor.init();

    final results = await extractor.search('shape of you');
    expect(results.sessionId, isNotEmpty);
    expect(results.items, isNotEmpty);
    expect(results.items.first.name, isNotEmpty);
    expect(results.items.first.infoType, isNot(InfoType.unknown));

    final suggestions = await extractor.getSuggestions('shape o');
    expect(suggestions, isA<List<String>>());
    expect(suggestions, isNotEmpty);

    await extractor.dispose(results.sessionId);
  });

  test('stream info round-trip', () async {
    await extractor.init();

    final info = await extractor.getStreamInfo(
      'https://youtube.com/watch?v=dQw4w9WgXcQ',
    );
    expect(info.id, isNotEmpty);
    expect(info.streamType, isNot(StreamType.unknown));
    expect(info.audioStreams, isNotEmpty);
    expect(info.bestAudioStream, isNotNull);

    final related = await extractor.getRelatedStreams(
      'https://youtube.com/watch?v=dQw4w9WgXcQ',
    );
    expect(related, isNotEmpty);
    expect(related.first.infoType, isNot(InfoType.unknown));
  });
}
