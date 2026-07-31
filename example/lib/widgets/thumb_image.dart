import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:yt_extractor/yt_extractor.dart';

/// Loads a [YtImage] (or a bare URL) into a cached network image with
/// graceful loading and error states.
///
/// Uses [CachedNetworkImage] so thumbnails are decoded at display size and
/// kept in a disk + memory cache, which keeps lists smooth while scrolling.
class ThumbImage extends StatelessWidget {
  const ThumbImage({
    super.key,
    this.image,
    this.url,
    this.width = 120,
    this.height = 68,
    this.borderRadius = 8,
  });

  final YtImage? image;
  final String? url;
  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final source = image?.url ?? url ?? '';
    final placeholder = const ColoredBox(color: Colors.black26);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final memCacheWidth = width.isFinite ? (width * dpr).round() : null;
    final memCacheHeight = height.isFinite ? (height * dpr).round() : null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child: source.isEmpty
            ? placeholder
            : CachedNetworkImage(
                imageUrl: source,
                width: width,
                height: height,
                fit: BoxFit.cover,
                memCacheWidth: memCacheWidth,
                memCacheHeight: memCacheHeight,
                placeholder: (_, _) => placeholder,
                errorWidget: (_, _, _) => placeholder,
                fadeInDuration: const Duration(milliseconds: 150),
                fadeInCurve: Curves.easeOut,
              ),
      ),
    );
  }
}
