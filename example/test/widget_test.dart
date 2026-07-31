import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yt_extractor_example/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('yt_extractor'), (
          call,
        ) async {
          switch (call.method) {
            case 'init':
              return null;
            default:
              throw PlatformException(
                code: 'extraction',
                message: 'not implemented in widget test',
              );
          }
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('yt_extractor'), null);
  });

  testWidgets('Example app renders the search input', (tester) async {
    await tester.pumpWidget(const YtExtractorExampleApp());
    await tester.pump();

    expect(find.text('Search YouTube'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
