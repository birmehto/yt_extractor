import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:yt_extractor/yt_extractor.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('extracts a public stream', (tester) async {
    final plugin = YtExtractor();
    await plugin.init();

    final info = await plugin.getStreamInfo(
      'https://www.youtube.com/watch?v=JGwWNGJdvx8',
    );
    expect(info.id, 'JGwWNGJdvx8');
    expect(info.bestAudioStream, isNotNull);
  });
}
