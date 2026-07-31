import 'package:flutter/services.dart';

import '../core/exceptions.dart';
import '../core/method_channel_client.dart';
import '../data/extractor_repository.dart';
import '../domain/models/channel.dart';
import '../domain/models/comment.dart';
import '../domain/models/kiosk.dart';
import '../domain/models/playlist.dart';
import '../domain/models/search_item.dart';
import '../domain/models/streaming_service_info.dart';
import '../domain/models/stream_info.dart';
import '../domain/paged_results.dart';
import '../domain/search_filter.dart';

/// High-level, user-friendly facade over the native NewPipe Extractor.
///
/// All methods are type-safe, throw typed [YtExtractorException]
/// subclasses on failure, and time out after [timeout]. This class carries
/// no transport or wire-protocol knowledge — swap the implementation (e.g.
/// for a Pigeon client) without touching callers.
class YtExtractor {
  YtExtractor({
    MethodChannel? channel,
    Duration timeout = const Duration(seconds: 90),
  }) : _repository = ExtractorRepository(
         MethodChannelClient(channel: channel),
         timeout: timeout,
       );

  final ExtractorRepository _repository;
  bool _initialized = false;

  /// Initializes the extractor and its HTTP downloader. Idempotent —
  /// safe to call multiple times.
  ///
  /// Calling this is optional: it runs automatically before the first
  /// extraction call. Call it early if you want initialization to happen
  /// on your own schedule (e.g. during app startup).
  Future<void> init() async {
    if (_initialized) return;
    await _repository.init();
    _initialized = true;
  }

  /// Runs [action] after ensuring the extractor is initialized.
  Future<T> _ensureInit<T>(Future<T> Function() action) async {
    await init();
    return action();
  }

  /// Returns the service that handles [url].
  Future<StreamingServiceInfo> getServiceByUrl(String url) =>
      _ensureInit(() => _repository.getServiceByUrl(url));

  /// Lists all registered services (YouTube, SoundCloud, PeerTube, …).
  Future<List<StreamingServiceInfo>> getServices() =>
      _ensureInit(() => _repository.getServices());

  /// Extracts full metadata and available streams for a single stream URL.
  ///
  /// [includeRelated] additionally fetches the related-videos rail, which
  /// costs an extra network request and inflates the payload. Prefer
  /// [getRelatedStreams] when you only need the rail.
  Future<StreamInfo> getStreamInfo(String url, {bool includeRelated = false}) =>
      _ensureInit(
        () => _repository.getStreamInfo(url, includeRelated: includeRelated),
      );

  /// Returns the streams related to [url].
  Future<List<SearchItem>> getRelatedStreams(String url) =>
      _ensureInit(() => _repository.getRelatedStreams(url));

  /// Searches the given service.
  ///
  /// [filter] restricts the result set (defaults to [SearchFilter.all]).
  /// [serviceId] selects the NewPipe service (defaults to YouTube).
  Future<PagedResults<SearchItem>> search(
    String query, {
    SearchFilter filter = SearchFilter.all,
    int? serviceId,
  }) => _ensureInit(
    () => _repository.search(query, filter: filter, serviceId: serviceId),
  );

  /// Returns autocomplete suggestions for [query].
  Future<List<String>> getSuggestions(String query) =>
      _ensureInit(() => _repository.getSuggestions(query));

  /// Extracts the first page of comments for a stream URL.
  Future<PagedResults<Comment>> getComments(String url) =>
      _ensureInit(() => _repository.getComments(url));

  /// Extracts a channel with its first page of content.
  Future<ChannelInfo> getChannel(String url) =>
      _ensureInit(() => _repository.getChannel(url));

  /// Lists the content tabs (Videos, Shorts, Live, Playlists, …) of a
  /// channel.
  Future<List<ChannelTab>> getChannelTabs(String url) =>
      _ensureInit(() => _repository.getChannelTabs(url));

  /// Extracts the first page of a channel tab (pass [ChannelTab.url]).
  Future<PagedResults<SearchItem>> getChannelTab(String url) =>
      _ensureInit(() => _repository.getChannelTab(url));

  /// Extracts a playlist with its first page of streams.
  Future<PlaylistInfo> getPlaylist(String url) =>
      _ensureInit(() => _repository.getPlaylist(url));

  /// Lists the kiosks (e.g. Trending, Music) available on a service.
  Future<List<KioskInfo>> getKiosks({int? serviceId}) =>
      _ensureInit(() => _repository.getKiosks(serviceId: serviceId));

  /// Extracts the first page of a kiosk (e.g. YouTube Trending Music).
  Future<PagedResults<SearchItem>> getKiosk(String kioskId, {int? serviceId}) =>
      _ensureInit(() => _repository.getKiosk(kioskId, serviceId: serviceId));

  /// Fetches the next page of an info-items session created by [search],
  /// [getChannel], [getChannelTab], [getPlaylist] or [getKiosk].
  Future<PagedResults<SearchItem>> loadMore(String sessionId) =>
      _ensureInit(() => _repository.loadMore(sessionId));

  /// Fetches the next page of a comments session created by [getComments].
  Future<PagedResults<Comment>> loadMoreComments(String sessionId) =>
      _ensureInit(() => _repository.loadMoreComments(sessionId));

  /// Releases the native session associated with [sessionId] early.
  /// Sessions are also evicted automatically after they expire.
  Future<void> dispose(String sessionId) =>
      _ensureInit(() => _repository.dispose(sessionId));
}
