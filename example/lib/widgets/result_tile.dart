import 'package:flutter/material.dart';
import 'package:yt_extractor/yt_extractor.dart';

import '../src/format.dart';
import 'thumb_image.dart';

/// A list tile for a [SearchItem] (stream, channel or playlist) with
/// thumbnail, name, uploader and stats.
class ResultTile extends StatelessWidget {
  const ResultTile({super.key, required this.item, this.onTap, this.trailing});

  final SearchItem item;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final isChannel = item.infoType == InfoType.channel;
    final subtitle = <String>[
      if (item.uploaderName != null && item.uploaderName!.isNotEmpty)
        item.uploaderName!,
      if (item.duration != null && item.duration! > 0)
        formatDuration(item.duration!),
      if (item.viewCount != null && item.viewCount! >= 0)
        '${formatCount(item.viewCount!)} views',
      if (item.streamCount != null && item.streamCount! > 0)
        '${item.streamCount} videos',
      if (item.textualUploadDate != null && item.textualUploadDate!.isNotEmpty)
        item.textualUploadDate!,
    ].join(' · ');

    return ListTile(
      onTap: onTap,
      leading: isChannel
          ? ThumbImage(url: item.thumbnailUrl, width: 48, height: 48)
          : ThumbImage(url: item.thumbnailUrl, width: 120, height: 68),
      title: Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: subtitle.isEmpty
          ? null
          : Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: trailing,
    );
  }
}
