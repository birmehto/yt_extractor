import 'package:flutter/material.dart';
import 'package:yt_extractor/yt_extractor.dart';

/// Loads a [YtImage] (or a bare URL) into an [Image.network] with
/// graceful loading and error states.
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: height,
        child: source.isEmpty
            ? const ColoredBox(color: Colors.black26)
            : Image.network(
                source,
                width: width,
                height: height,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                errorBuilder: (_, _, _) =>
                    const ColoredBox(color: Colors.black26),
              ),
      ),
    );
  }
}
