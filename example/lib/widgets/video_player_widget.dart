import 'package:better_player_plus/better_player_plus.dart';
import 'package:flutter/material.dart';

import '../src/log.dart';

/// In-app video player for a direct media stream URL.
///
/// Plays the given stream inline with built-in controls (play/pause, progress,
/// mute, fullscreen and playback speed). Falls back to a retryable error state
/// when playback fails.
class VideoPlayerWidget extends StatefulWidget {
  const VideoPlayerWidget({super.key, required this.url, this.autoplay = true});

  final String url;
  final bool autoplay;

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late final BetterPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = _buildController(widget.url);
  }

  @override
  void didUpdateWidget(covariant VideoPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _controller.setupDataSource(_dataSource(widget.url));
    }
  }

  BetterPlayerController _buildController(String url) {
    Log.info('VideoPlayerWidget', 'initializing $url');
    return BetterPlayerController(
      BetterPlayerConfiguration(
        aspectRatio: 16 / 9,
        fit: BoxFit.contain,
        autoPlay: widget.autoplay,
        autoDispose: false,
        controlsConfiguration: const BetterPlayerControlsConfiguration(
          progressBarPlayedColor: Colors.red,
          progressBarHandleColor: Colors.red,
        ),
        eventListener: _onPlayerEvent,
      ),
      betterPlayerDataSource: _dataSource(url),
    );
  }

  BetterPlayerDataSource _dataSource(String url) {
    return BetterPlayerDataSource(BetterPlayerDataSourceType.network, url);
  }

  void _onPlayerEvent(BetterPlayerEvent event) {
    if (event.betterPlayerEventType == BetterPlayerEventType.exception) {
      Log.error(
        'VideoPlayerWidget',
        'playback exception',
        event.parameters?['exception'],
      );
    } else if (event.betterPlayerEventType == BetterPlayerEventType.play) {
      Log.debug('VideoPlayerWidget', 'playback started');
    }
  }

  @override
  void dispose() {
    Log.debug('VideoPlayerWidget', 'dispose');
    _controller.dispose(forceDispose: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: BetterPlayer(controller: _controller),
    );
  }
}
