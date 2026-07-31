import '../map_utils.dart';
import 'yt_image.dart';
import 'search_item.dart';

/// A playlist with its first page of streams.
class PlaylistInfo {
  const PlaylistInfo({
    required this.name,
    required this.url,
    this.uploaderName = '',
    this.uploaderAvatar = '',
    this.streamCount = -1,
    this.description = '',
    this.thumbnails = const [],
    required this.sessionId,
    this.items = const [],
    this.hasNext = false,
  });

  final String name;
  final String url;
  final String uploaderName;
  final String uploaderAvatar;
  final int streamCount;
  final String description;
  final List<YtImage> thumbnails;

  /// Native session for the first page of streams.
  final String sessionId;
  final List<SearchItem> items;
  final bool hasNext;

  String? get thumbnailUrl => thumbnails.isEmpty ? null : thumbnails.first.url;

  factory PlaylistInfo.fromMap(Map<dynamic, dynamic> map) => PlaylistInfo(
    name: asString(map['name']),
    url: asString(map['url']),
    uploaderName: asString(map['uploaderName']),
    uploaderAvatar: asString(map['uploaderAvatar']),
    streamCount: asInt(map['streamCount'], -1),
    description: asString(map['description']),
    thumbnails: asObjectList(map['thumbnails'], YtImage.fromMap),
    sessionId: asString(map['sessionId']),
    items: asObjectList(map['items'], SearchItem.fromMap),
    hasNext: asBool(map['hasNext']),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlaylistInfo &&
          other.name == name &&
          other.url == url &&
          other.uploaderName == uploaderName &&
          other.uploaderAvatar == uploaderAvatar &&
          other.streamCount == streamCount &&
          other.description == description &&
          listEquals(other.thumbnails, thumbnails) &&
          other.sessionId == sessionId &&
          listEquals(other.items, items) &&
          other.hasNext == hasNext;

  @override
  int get hashCode => Object.hash(
    name,
    url,
    uploaderName,
    uploaderAvatar,
    streamCount,
    description,
    Object.hashAll(thumbnails),
    sessionId,
    Object.hashAll(items),
    hasNext,
  );

  @override
  String toString() => 'PlaylistInfo(name: $name, url: $url)';
}
