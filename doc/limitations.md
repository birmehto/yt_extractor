# Limitations

## Android only

The NewPipe Extractor is a JVM library. This plugin shells out to it through
a Kotlin `MethodChannel`, so only Android is supported. Other platforms
would need a different extraction backend.

## Signed media URLs

Stream URLs are signed and expire — typically within a few hours. Always
re-extract `getStreamInfo` right before playback instead of persisting URLs.

## No authentication

Only public content is supported. There is no login flow, no age-gate
bypass, and no `po_token` handling, so some videos (e.g. age-restricted or
heavily protected ones) may refuse to extract.

## Rate limiting / captchas

YouTube can challenge requests with a captcha, usually surfaced as a 429 and
mapped to `ReCaptchaException`. The correct response is to back off and
retry later. The plugin does not and cannot solve captchas.

## Extraction stability

YouTube changes its inner pages from time to time. When that happens,
extraction can fail with `ExtractionException` until the NewPipe Extractor
dependency is updated.

## Not a player

This is an *extractor*. It returns URLs and metadata; pairing it with a
player such as `just_audio`, `media_kit` or `video_player` is up to you.
