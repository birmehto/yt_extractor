import 'package:equatable/equatable.dart';
import '../map_utils.dart';

/// A chapter/segment marker within a stream (e.g. a song section or
/// chapter break).
class StreamSegment extends Equatable {
  const StreamSegment({
    required this.title,
    required this.startTimeSeconds,
    required this.url,
    required this.previewUrl,
    required this.channelName,
  });

  /// Segment title (e.g. "Intro", "Chorus").
  final String title;

  /// Start time of the segment in seconds.
  final int startTimeSeconds;

  /// URL that plays the stream starting at this segment.
  final String url;

  /// Preview image for the segment, empty when unavailable.
  final String previewUrl;

  /// Uploader name of the segment (e.g. song artist), empty for plain
  /// chapters.
  final String channelName;

  factory StreamSegment.fromMap(Map<dynamic, dynamic> map) => StreamSegment(
    title: asString(map['title']),
    startTimeSeconds: asInt(map['startTimeSeconds']),
    url: asString(map['url']),
    previewUrl: asString(map['previewUrl']),
    channelName: asString(map['channelName']),
  );

  @override
  List<Object?> get props => [
    title,
    startTimeSeconds,
    url,
    previewUrl,
    channelName,
  ];

  @override
  String toString() =>
      'StreamSegment(title: $title, startTimeSeconds: $startTimeSeconds)';
}
