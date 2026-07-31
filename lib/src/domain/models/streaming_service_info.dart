import '../map_utils.dart';

/// Information about a NewPipe service (YouTube, SoundCloud, PeerTube, …).
class StreamingServiceInfo {
  const StreamingServiceInfo({required this.id, this.name = '', this.url = ''});

  /// Numeric service id used by the native extractor.
  final int id;

  /// Display name (e.g. "YouTube").
  final String name;

  /// The URL the service was resolved from (empty in service listings).
  final String url;

  factory StreamingServiceInfo.fromMap(Map<dynamic, dynamic> map) =>
      StreamingServiceInfo(
        id: asInt(map['id']),
        name: asString(map['name']),
        url: asString(map['url']),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StreamingServiceInfo &&
          other.id == id &&
          other.name == name &&
          other.url == url;

  @override
  int get hashCode => Object.hash(id, name, url);

  @override
  String toString() => 'StreamingServiceInfo(id: $id, name: $name, url: $url)';
}
