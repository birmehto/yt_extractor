/// A Flutter plugin that wraps the [NewPipe Extractor]
/// (https://github.com/TeamNewPipe/NewPipeExtractor) and exposes it over a
/// platform channel.
///
/// Extract streams, audio, video, metadata, search results, comments,
/// channels, playlists, trending content and more from YouTube — and other
/// services — without any API keys.
library;

export 'src/client/yt_extractor.dart';
export 'src/core/exceptions.dart';
export 'src/domain/models/channel.dart';
export 'src/domain/models/comment.dart';
export 'src/domain/models/kiosk.dart';
export 'src/domain/models/meta_info.dart';
export 'src/domain/models/yt_image.dart';
export 'src/domain/models/playlist.dart';
export 'src/domain/models/search_item.dart';
export 'src/domain/models/stream_info.dart';
export 'src/domain/models/stream_segment.dart';
export 'src/domain/models/streaming_service_info.dart';
export 'src/domain/paged_results.dart';
export 'src/domain/search_filter.dart';
