import 'package:flutter/services.dart';

import 'exceptions.dart';

/// Low-level transport for the native `yt_extractor` channel.
///
/// Owns the [MethodChannel] and translates platform errors into the typed
/// exception hierarchy from [exceptions.dart]. This class contains zero
/// domain knowledge on purpose: switching the transport (e.g. to a Pigeon
/// client) only requires replacing this one class.
class MethodChannelClient {
  MethodChannelClient({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(_channelName);

  static const String _channelName = 'yt_extractor';

  final MethodChannel _channel;

  /// Invokes [method] on the native plugin, mapping platform errors to
  /// typed [YtExtractorException] subclasses.
  Future<Object?> invoke(
    String method, [
    Map<String, dynamic> arguments = const {},
  ]) async {
    try {
      return await _channel.invokeMethod<Object?>(method, arguments);
    } on PlatformException catch (error) {
      throw _mapPlatformError(error);
    } on MissingPluginException {
      throw const PluginNotRegisteredException();
    }
  }
}

YtExtractorException _mapPlatformError(PlatformException error) {
  switch (error.code) {
    case ExtractorErrorCode.reCaptcha:
      return ReCaptchaException(
        error.message ?? 'YouTube requested a captcha. Try again later.',
      );
    case ExtractorErrorCode.network:
      return NetworkException(error.message ?? 'Network error.');
    case ExtractorErrorCode.sessionExpired:
      return SessionExpiredException(
        error.message ?? 'Pagination session expired.',
      );
    case ExtractorErrorCode.invalidArgument:
      return InvalidArgumentException(error.message ?? 'Invalid argument.');
    case ExtractorErrorCode.notFound:
      return NotFoundException(error.message ?? 'Not found.');
    default:
      return ExtractionException(
        error.message ?? 'NewPipe extractor error: ${error.code}',
      );
  }
}
