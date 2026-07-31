/// Error codes returned by the native Android plugin.
///
/// These are mirrored by the typed exceptions in this file so that callers
/// can react to specific failure modes (rate limiting, missing sessions,
/// network problems, …) without parsing message strings.
abstract final class ExtractorErrorCode {
  static const String reCaptcha = 're_captcha';
  static const String network = 'network';
  static const String sessionExpired = 'session_expired';
  static const String invalidArgument = 'invalid_argument';
  static const String notFound = 'not_found';
  static const String extraction = 'extraction';
}

/// Base class for every error surfaced by the native extractor.
sealed class YtExtractorException implements Exception {
  const YtExtractorException(this.message);

  /// Human-readable description of what went wrong.
  final String message;

  @override
  String toString() => message;
}

/// The service challenged the request with a captcha (usually HTTP 429).
class ReCaptchaException extends YtExtractorException {
  const ReCaptchaException(super.message);
}

/// A network-level failure (DNS, connection refused, timeouts, …).
class NetworkException extends YtExtractorException {
  const NetworkException(super.message);
}

/// The native pagination session is missing or has expired.
class SessionExpiredException extends YtExtractorException {
  const SessionExpiredException(super.message);
}

/// A call was made with invalid arguments.
class InvalidArgumentException extends YtExtractorException {
  const InvalidArgumentException(super.message);
}

/// The requested resource (service, stream, channel…) could not be found.
class NotFoundException extends YtExtractorException {
  const NotFoundException(super.message);
}

/// The extractor failed while parsing the remote page.
class ExtractionException extends YtExtractorException {
  const ExtractionException(super.message);
}

/// A call exceeded the configured timeout.
class ExtractorTimeoutException extends YtExtractorException {
  const ExtractorTimeoutException()
    : super('NewPipe Extractor call timed out.');
}

/// The plugin is not registered on the current platform.
class PluginNotRegisteredException extends YtExtractorException {
  const PluginNotRegisteredException()
    : super('NewPipe Extractor plugin is not registered on this platform.');
}
