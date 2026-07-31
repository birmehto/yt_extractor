import 'package:equatable/equatable.dart';
import '../map_utils.dart';

/// Information about a NewPipe service (YouTube, SoundCloud, PeerTube, …).
class StreamingServiceInfo extends Equatable {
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
  List<Object?> get props => [id, name, url];

  @override
  String toString() => 'StreamingServiceInfo(id: $id, name: $name, url: $url)';
}
