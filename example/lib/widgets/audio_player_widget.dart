import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../src/log.dart';

/// Now-playing controls for an [AudioPlayer]: play/pause, a seekable
/// progress bar and elapsed/total time.
class AudioPlayerWidget extends StatefulWidget {
  const AudioPlayerWidget({
    super.key,
    required this.player,
    required this.title,
    required this.subtitle,
    required this.onStop,
  });

  final AudioPlayer player;
  final String title;
  final String subtitle;
  final VoidCallback onStop;

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  Duration _position = Duration.zero;
  Duration? _duration;
  bool _playing = false;
  bool _dragging = false;
  double _dragValue = 0;

  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<PlayerState>? _stateSub;

  @override
  void initState() {
    super.initState();
    _positionSub = widget.player.positionStream.listen((position) {
      if (!mounted || _dragging) return;
      setState(() => _position = position);
    });
    _durationSub = widget.player.durationStream.listen((duration) {
      if (!mounted) return;
      setState(() => _duration = duration);
    });
    _stateSub = widget.player.playerStateStream.listen((state) {
      if (!mounted) return;
      if (_playing != state.playing) {
        Log.info('AudioPlayerWidget', 'playing: ${state.playing}');
        setState(() => _playing = state.playing);
      }
    });
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    _stateSub?.cancel();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    try {
      if (_playing) {
        await widget.player.pause();
      } else {
        await widget.player.play();
      }
    } catch (e) {
      if (!mounted) return;
      Log.error('AudioPlayerWidget', 'playback toggle failed', e);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Playback failed: $e')));
    }
  }

  Future<void> _seek(double value) async {
    final duration = _duration;
    if (duration == null) return;
    setState(() {
      _dragging = true;
      _dragValue = value;
    });
    await widget.player.seek(Duration(milliseconds: value.round()));
    if (!mounted) return;
    setState(() {
      _position = Duration(milliseconds: value.round());
      _dragging = false;
    });
  }

  String _fmt(Duration d) {
    final total = d.inSeconds;
    final h = (total ~/ 3600);
    final m = ((total % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (total % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final duration = _duration;
    final maxMs = duration == null || duration == Duration.zero
        ? 1.0
        : duration.inMilliseconds.toDouble();
    final positionMs = _dragging
        ? _dragValue
        : _position.inMilliseconds.toDouble().clamp(0.0, maxMs);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_playing ? Icons.graphic_eq : Icons.headphones),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        widget.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: _playing ? 'Pause' : 'Play',
                  icon: Icon(_playing ? Icons.pause_circle : Icons.play_circle),
                  iconSize: 36,
                  onPressed: _togglePlay,
                ),
                IconButton(
                  tooltip: 'Stop',
                  icon: const Icon(Icons.stop),
                  onPressed: widget.onStop,
                ),
              ],
            ),
            Slider(
              value: positionMs.clamp(0.0, maxMs),
              max: maxMs,
              onChanged: duration == null
                  ? null
                  : (value) {
                      setState(() {
                        _dragging = true;
                        _dragValue = value;
                      });
                    },
              onChangeEnd: duration == null ? null : _seek,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_fmt(_position), style: theme.textTheme.labelSmall),
                  Text(
                    _fmt(duration ?? Duration.zero),
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
