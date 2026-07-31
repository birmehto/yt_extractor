import 'package:equatable/equatable.dart';
import 'map_utils.dart';

/// A page of paginated results tied to a native session.
///
/// Pass [sessionId] to `YtExtractor.loadMore` (or
/// `YtExtractor.loadMoreComments` for comment sessions) to fetch the
/// next page, and to `YtExtractor.dispose` to release the session
/// early.
class PagedResults<T> extends Equatable {
  const PagedResults({
    required this.sessionId,
    required this.items,
    required this.hasNext,
  });

  /// Identifier of the native pagination session.
  final String sessionId;

  final List<T> items;

  /// Whether another page is available via `loadMore`.
  final bool hasNext;

  factory PagedResults.fromMap(
    Map<dynamic, dynamic> map,
    T Function(Map<dynamic, dynamic> map) parse,
  ) => PagedResults(
    sessionId: asString(map['sessionId']),
    items: asObjectList(map['items'], parse),
    hasNext: asBool(map['hasNext']),
  );

  @override
  List<Object?> get props => [sessionId, items, hasNext];

  @override
  String toString() =>
      'PagedResults(sessionId: $sessionId, items: ${items.length}, '
      'hasNext: $hasNext)';
}
