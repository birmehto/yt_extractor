import 'package:equatable/equatable.dart';
import '../map_utils.dart';

/// A remote image with optional resolution metadata.
class YtImage extends Equatable {
  const YtImage({
    required this.url,
    this.width = 0,
    this.height = 0,
    this.resolutionLevel = '',
  });

  final String url;
  final int width;
  final int height;
  final String resolutionLevel;

  factory YtImage.fromMap(Map<dynamic, dynamic> map) => YtImage(
    url: asString(map['url']),
    width: asInt(map['width']),
    height: asInt(map['height']),
    resolutionLevel: asString(map['resolutionLevel']),
  );

  @override
  List<Object?> get props => [url, width, height, resolutionLevel];

  @override
  String toString() => 'YtImage(url: $url, width: $width, height: $height)';
}
