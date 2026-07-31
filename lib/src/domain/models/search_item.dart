import '../map_utils.dart';
import 'yt_image.dart';

/// The kind of content an info item represents.
enum InfoType { stream, channel, playlist, live, unknown }

/// A single item in search, channel, playlist, kiosk or related-streams
/// results.
class SearchItem {
  const SearchItem({
    required this.infoType,
    required this.name,
    required this.url,
    this.thumbnails = const [],
    this.uploaderName,
    this.duration,
    this.viewCount,
    this.subscriberCount,
    this.verified,
    this.streamCount,
    this.textualUploadDate,
    this.uploadDate,
  });

  final InfoType infoType;
  final String name;
  final String url;
  final List<YtImage> thumbnails;

  /// Stream / playlist uploader name.
  final String? uploaderName;

  /// Stream duration in seconds.
  final int? duration;

  /// Stream view count.
  final int? viewCount;

  /// Channel subscriber count.
  final int? subscriberCount;

  /// Channel verified flag.
  final bool? verified;

  /// Playlist stream count.
  final int? streamCount;

  /// Human-readable upload date (e.g. "2 years ago").
  final String? textualUploadDate;

  /// Exact upload date, when available.
  final DateTime? uploadDate;

  String? get thumbnailUrl => thumbnails.isEmpty ? null : thumbnails.first.url;

  factory SearchItem.fromMap(Map<dynamic, dynamic> map) {
    return SearchItem(
      infoType: enumFromName(
        InfoType.values,
        map['infoType'],
        fallback: InfoType.unknown,
      ),
      name: asString(map['name']),
      url: asString(map['url']),
      thumbnails: asObjectList(map['thumbnails'], YtImage.fromMap),
      uploaderName: asNullableString(map['uploaderName']),
      duration: asNullableInt(map['duration']),
      viewCount: asNullableInt(map['viewCount']),
      subscriberCount: asNullableInt(map['subscriberCount']),
      verified: asNullableBool(map['verified']),
      streamCount: asNullableInt(map['streamCount']),
      textualUploadDate: asNullableString(map['textualUploadDate']),
      uploadDate: asDate(map['uploadDate']),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SearchItem &&
          other.infoType == infoType &&
          other.name == name &&
          other.url == url &&
          listEquals(other.thumbnails, thumbnails) &&
          other.uploaderName == uploaderName &&
          other.duration == duration &&
          other.viewCount == viewCount &&
          other.subscriberCount == subscriberCount &&
          other.verified == verified &&
          other.streamCount == streamCount &&
          other.textualUploadDate == textualUploadDate &&
          other.uploadDate == uploadDate;

  @override
  int get hashCode => Object.hash(
    infoType,
    name,
    url,
    Object.hashAll(thumbnails),
    uploaderName,
    duration,
    viewCount,
    subscriberCount,
    verified,
    streamCount,
    textualUploadDate,
    uploadDate,
  );

  @override
  String toString() =>
      'SearchItem(infoType: $infoType, name: $name, url: $url)';
}
