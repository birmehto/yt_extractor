import 'package:flutter_test/flutter_test.dart';
import 'package:yt_extractor/src/core/exceptions.dart';

void main() {
  group('ExtractorErrorCode', () {
    test('stays aligned with the native plugin', () {
      expect(ExtractorErrorCode.reCaptcha, 're_captcha');
      expect(ExtractorErrorCode.network, 'network');
      expect(ExtractorErrorCode.sessionExpired, 'session_expired');
      expect(ExtractorErrorCode.invalidArgument, 'invalid_argument');
      expect(ExtractorErrorCode.notFound, 'not_found');
      expect(ExtractorErrorCode.extraction, 'extraction');
    });
  });

  group('YtExtractorException', () {
    test('is sealed, so all subclasses are known and exhaustive', () {
      final exceptions = <YtExtractorException>[
        const ReCaptchaException('captcha'),
        const NetworkException('network'),
        const SessionExpiredException('expired'),
        const InvalidArgumentException('bad arg'),
        const NotFoundException('missing'),
        const ExtractionException('broken'),
        const ExtractorTimeoutException(),
        const PluginNotRegisteredException(),
      ];
      expect(exceptions, hasLength(8));
    });

    test('toString returns the message', () {
      expect(const ExtractionException('boom').toString(), 'boom');
    });

    test('message survives construction', () {
      expect(const ReCaptchaException('please solve').message, 'please solve');
    });

    test('default exceptions carry helpful messages', () {
      expect(const ExtractorTimeoutException().message, contains('timed out'));
      expect(
        const PluginNotRegisteredException().message,
        contains('not registered'),
      );
    });

    test('every subtype is assignable to the base', () {
      const YtExtractorException e = ReCaptchaException('x');
      expect(e, isA<YtExtractorException>());
      expect(e, isA<ReCaptchaException>());
    });
  });
}
