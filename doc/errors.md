# Errors

Every failure throws a subclass of `YtExtractorException`. Catch the most
specific type you can handle; fall back to the base class for everything
else.

| Exception | Meaning | Action |
| --------- | ------- | ------ |
| `ReCaptchaException` | The service challenged the request (usually HTTP 429). | Wait, then retry later. Back off exponentially. |
| `NetworkException` | DNS, connection refused, timeout at the HTTP layer. | Check connectivity and retry. |
| `SessionExpiredException` | A pagination session is missing or has expired. | Restart the extraction (re-search / re-extract). |
| `InvalidArgumentException` | The call was made with invalid arguments. | Fix the caller — this is a programming error. |
| `NotFoundException` | The resource could not be found (e.g. the native HTTP layer received a 404). | Validate the URL before calling. |
| `ExtractionException` | The extractor failed to parse the remote page. | Retry; if persistent, the page layout may have changed. |
| `ExtractorTimeoutException` | The call exceeded the configured timeout. | Increase the timeout or retry. |
| `PluginNotRegisteredException` | The native plugin is not registered on this platform. | Only fixable by re-installing / supporting the platform; `init()` is otherwise automatic. |

## Example

```dart
try {
  final info = await extractor.getStreamInfo(url);
} on ReCaptchaException {
  // YouTube is rate-limiting us.
} on NetworkException {
  // Device is offline.
} on YtExtractorException catch (e) {
  // Anything else.
}
```

All exceptions expose a human-readable `message` and their `toString()` is
the message.
