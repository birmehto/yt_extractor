import 'dart:async';

import '../core/exceptions.dart';
import '../core/method_channel_client.dart';
import '../domain/map_utils.dart';
import '../domain/models/channel.dart';
import '../domain/models/comment.dart';
import '../domain/models/kiosk.dart';
import '../domain/models/playlist.dart';
import '../domain/models/search_item.dart';
import '../domain/models/streaming_service_info.dart';
import '../domain/models/stream_info.dart';
import '../domain/paged_results.dart';
import '../domain/search_filter.dart';

/// Data-access layer for the NewPipe Extractor.
///
/// Encapsulates everything about talking to the native plugin: method
/// names, argument maps, and parsing platform results into domain models.
/// It is the single place that knows the wire protocol, so switching the
/// transport (e.g. for a Pigeon client) only requires replacing
/// [MethodChannelClient] and this class.
class ExtractorRepository {
  ExtractorRepository(
    this._client, {
    this.timeout = const Duration(seconds: 90),
  });

  final MethodChannelClient _client;

  /// Maximum time any single call may take before an
  /// [ExtractorTimeoutException] is thrown.
  final Duration timeout;

  Future<T> _execute<T>(Future<T> Function() action) async {
    try {
      return await action().timeout(timeout);
    } on TimeoutException {
      throw const ExtractorTimeoutException();
    }
  }

  Map<dynamic, dynamic> _requireMap(Object? value, String method) {
    if (value is Map) return Map<dynamic, dynamic>.from(value);
    throw ExtractionException('Unexpected response from native "$method".');
  }

  List<dynamic> _requireList(Object? value, String method) {
    if (value is List) return value;
    throw ExtractionException('Unexpected response from native "$method".');
  }

  Future<void> init() => _execute(() async {
    await _client.invoke('init');
  });

  Future<StreamingServiceInfo> getServiceByUrl(String url) =>
      _execute(() async {
        final result = await _client.invoke('getServiceByUrl', {'url': url});
        return StreamingServiceInfo.fromMap(
          _requireMap(result, 'getServiceByUrl'),
        );
      });

  Future<List<StreamingServiceInfo>> getServices() => _execute(() async {
    final result = await _client.invoke('getServices');
    return _requireList(
      result,
      'getServices',
    ).map((e) => StreamingServiceInfo.fromMap(mapFrom(e))).toList();
  });

  Future<StreamInfo> getStreamInfo(String url, {bool includeRelated = false}) =>
      _execute(() async {
        final result = await _client.invoke('getStreamInfo', {
          'url': url,
          'includeRelated': includeRelated,
        });
        return StreamInfo.fromMap(_requireMap(result, 'getStreamInfo'));
      });

  Future<List<SearchItem>> getRelatedStreams(String url) => _execute(() async {
    final result = await _client.invoke('getRelatedStreams', {'url': url});
    return _requireList(
      result,
      'getRelatedStreams',
    ).map((e) => SearchItem.fromMap(mapFrom(e))).toList();
  });

  Future<PagedResults<SearchItem>> search(
    String query, {
    SearchFilter filter = SearchFilter.all,
    int? serviceId,
  }) => _execute(() async {
    final result = await _client.invoke('search', {
      'query': query,
      'filter': filter.value,
      'serviceId': serviceId,
    });
    return PagedResults.fromMap(
      _requireMap(result, 'search'),
      SearchItem.fromMap,
    );
  });

  Future<List<String>> getSuggestions(String query) => _execute(() async {
    final result = await _client.invoke('getSuggestions', {'query': query});
    return _requireList(result, 'getSuggestions').whereType<String>().toList();
  });

  Future<PagedResults<Comment>> getComments(String url) => _execute(() async {
    final result = await _client.invoke('getComments', {'url': url});
    return PagedResults.fromMap(
      _requireMap(result, 'getComments'),
      Comment.fromMap,
    );
  });

  Future<ChannelInfo> getChannel(String url) => _execute(() async {
    final result = await _client.invoke('getChannel', {'url': url});
    return ChannelInfo.fromMap(_requireMap(result, 'getChannel'));
  });

  Future<List<ChannelTab>> getChannelTabs(String url) => _execute(() async {
    final result = await _client.invoke('getChannelTabs', {'url': url});
    return _requireList(
      result,
      'getChannelTabs',
    ).map((e) => ChannelTab.fromMap(mapFrom(e))).toList();
  });

  Future<PagedResults<SearchItem>> getChannelTab(String url) =>
      _execute(() async {
        final result = await _client.invoke('getChannelTab', {'url': url});
        return PagedResults.fromMap(
          _requireMap(result, 'getChannelTab'),
          SearchItem.fromMap,
        );
      });

  Future<PlaylistInfo> getPlaylist(String url) => _execute(() async {
    final result = await _client.invoke('getPlaylist', {'url': url});
    return PlaylistInfo.fromMap(_requireMap(result, 'getPlaylist'));
  });

  Future<List<KioskInfo>> getKiosks({int? serviceId}) => _execute(() async {
    final result = await _client.invoke('getKiosks', {'serviceId': serviceId});
    return _requireList(
      result,
      'getKiosks',
    ).map((e) => KioskInfo.fromMap(mapFrom(e))).toList();
  });

  Future<PagedResults<SearchItem>> getKiosk(String kioskId, {int? serviceId}) =>
      _execute(() async {
        final result = await _client.invoke('getKiosk', {
          'kioskId': kioskId,
          'serviceId': serviceId,
        });
        return PagedResults.fromMap(
          _requireMap(result, 'getKiosk'),
          SearchItem.fromMap,
        );
      });

  /// Fetches the next page of an info-items session (search, channel tab,
  /// playlist, kiosk).
  Future<PagedResults<SearchItem>> loadMore(String sessionId) => _execute(
    () async {
      final result = await _client.invoke('loadMore', {'sessionId': sessionId});
      return PagedResults.fromMap(
        _requireMap(result, 'loadMore'),
        SearchItem.fromMap,
      );
    },
  );

  /// Fetches the next page of a comments session.
  Future<PagedResults<Comment>> loadMoreComments(String sessionId) =>
      _execute(() async {
        final result = await _client.invoke('loadMoreComments', {
          'sessionId': sessionId,
        });
        return PagedResults.fromMap(
          _requireMap(result, 'loadMoreComments'),
          Comment.fromMap,
        );
      });

  Future<void> dispose(String sessionId) => _execute(() async {
    await _client.invoke('dispose', {'sessionId': sessionId});
  });
}
