import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../src/log.dart';

/// In-app video player for a direct media stream URL.
///
/// Plays the given stream inline with play/pause and a progress bar. Falls
/// back to a retryable error state when initialization fails.
class VideoPlayerWidget extends StatefulWidget {
  const VideoPlayerWidget({super.key, required this.url, this.autoplay = true});

  final String url;
  final bool autoplay;

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late final VideoPlayerController _controller;
  bool _initialized = false;
  bool _failed = false;
  String _error = '';
  bool _muted = false;

  @override
  void initState() {
    super.initState();
    _init(widget.url);
  }

  @override
  void didUpdateWidget(covariant VideoPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _init(widget.url);
    }
  }

  Future<void> _init(String url) async {
    setState(() {
      _initialized = false;
      _failed = false;
      _error = '';
    });
    Log.info('VideoPlayerWidget', 'initializing $url');
    _controller = VideoPlayerController.networkUrl(Uri.parse(url));
    try {
      await _controller.initialize();
      if (!mounted) return;
      setState(() => _initialized = true);
      if (widget.autoplay) {
        await _controller.play();
        Log.info('VideoPlayerWidget', 'autoplay started');
      }
    } catch (e) {
      Log.error('VideoPlayerWidget', 'init failed', e);
      if (!mounted) return;
      setState(() {
        _failed = true;
        _error = '$e';
      });
    }
  }

  @override
  void dispose() {
    Log.debug('VideoPlayerWidget', 'dispose');
    _controller.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (!_initialized) return;
    if (_controller.value.isPlaying) {
      await _controller.pause();
    } else {
      await _controller.play();
    }
  }

  Future<void> _toggleMute() async {
    if (!_initialized) return;
    setState(() => _muted = !_muted);
    await _controller.setVolume(_muted ? 0 : 1);
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return Card(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Icon(Icons.error_outline, color: Colors.redAccent),
              const SizedBox(height: 8),
              const Text('Video playback failed'),
              const SizedBox(height: 4),
              Text(
                _error,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => _init(widget.url),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_initialized) {
      return const SizedBox(
        height: 240,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final value = _controller.value;
    return AspectRatio(
      aspectRatio: value.aspectRatio == 0 ? 16 / 9 : value.aspectRatio,
      child: Stack(
        alignment: Alignment.center,
        children: [
          VideoPlayer(_controller),
          if (!value.isPlaying)
            IconButton(
              tooltip: 'Play',
              iconSize: 64,
              icon: const Icon(Icons.play_circle_outline, size: 64),
              onPressed: _togglePlay,
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              color: Colors.black.withValues(alpha: 0.6),
              child: Row(
                children: [
                  IconButton(
                    tooltip: value.isPlaying ? 'Pause' : 'Play',
                    icon: Icon(
                      value.isPlaying ? Icons.pause : Icons.play_arrow,
                    ),
                    color: Colors.white,
                    onPressed: _togglePlay,
                  ),
                  Expanded(
                    child: VideoProgressIndicator(
                      _controller,
                      allowScrubbing: true,
                      colors: const VideoProgressColors(
                        playedColor: Colors.red,
                        bufferedColor: Colors.white38,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: _muted ? 'Unmute' : 'Mute',
                    icon: Icon(_muted ? Icons.volume_off : Icons.volume_up),
                    color: Colors.white,
                    onPressed: _toggleMute,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
