import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../src/log.dart';

/// Now-playing controls for an [AudioPlayer]: play/pause, ±10s skipping, a
/// seekable progress bar and elapsed/total time.
///
/// Shows an animated equalizer while playing and a buffering indicator while
/// the player loads audio.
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
  bool _buffering = false;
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
      final buffering =
          state.processingState == ProcessingState.buffering ||
          state.processingState == ProcessingState.loading;
      if (_playing != state.playing || _buffering != buffering) {
        Log.info(
          'AudioPlayerWidget',
          'playing: ${state.playing}, buffering: $buffering',
        );
        setState(() {
          _playing = state.playing;
          _buffering = buffering;
        });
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

  Future<void> _skip(Duration delta) async {
    final duration = _duration;
    var target = _position + delta;
    if (duration != null) {
      target = _clamp(target, duration);
    }
    try {
      await widget.player.seek(target);
      if (!mounted) return;
      setState(() => _position = target);
    } catch (e) {
      if (!mounted) return;
      Log.error('AudioPlayerWidget', 'seek failed', e);
    }
  }

  Duration _clamp(Duration value, Duration max) {
    if (value < Duration.zero) return Duration.zero;
    if (value > max) return max;
    return value;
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
    final colors = theme.colorScheme;
    final duration = _duration;
    final maxMs = duration == null || duration == Duration.zero
        ? 1.0
        : duration.inMilliseconds.toDouble();
    final positionMs = _dragging
        ? _dragValue
        : _position.inMilliseconds.toDouble().clamp(0.0, maxMs);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 0,
      color: colors.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colors.primary,
                        colors.primary.withValues(alpha: 0.7),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _EqualizerBars(playing: _playing, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Stop',
                  icon: const Icon(Icons.close),
                  onPressed: widget.onStop,
                ),
              ],
            ),
            const SizedBox(height: 4),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                activeTrackColor: colors.primary,
                inactiveTrackColor: colors.outlineVariant,
                thumbColor: colors.primary,
                overlayColor: colors.primary.withValues(alpha: 0.12),
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
              ),
              child: Slider(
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
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'Back 10s',
                  iconSize: 28,
                  icon: const Icon(Icons.replay_10),
                  onPressed: () => _skip(const Duration(seconds: -10)),
                ),
                const SizedBox(width: 8),
                _PlayPauseButton(
                  playing: _playing,
                  buffering: _buffering,
                  onPressed: _togglePlay,
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Forward 10s',
                  iconSize: 28,
                  icon: const Icon(Icons.forward_10),
                  onPressed: () => _skip(const Duration(seconds: 10)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Large filled play/pause button with an optional buffering spinner overlay.
class _PlayPauseButton extends StatelessWidget {
  const _PlayPauseButton({
    required this.playing,
    required this.buffering,
    required this.onPressed,
  });

  final bool playing;
  final bool buffering;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: 64,
      height: 64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          IconButton.filled(
            tooltip: playing ? 'Pause' : 'Play',
            iconSize: 32,
            icon: Icon(playing ? Icons.pause : Icons.play_arrow),
            onPressed: onPressed,
          ),
          if (buffering)
            SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: colors.onPrimary,
              ),
            ),
        ],
      ),
    );
  }
}

/// Animated equalizer bars that dance while audio is playing and rest at a
/// fixed height when paused.
class _EqualizerBars extends StatefulWidget {
  const _EqualizerBars({required this.playing, required this.color});

  final bool playing;
  final Color color;

  @override
  State<_EqualizerBars> createState() => _EqualizerBarsState();
}

class _EqualizerBarsState extends State<_EqualizerBars>
    with SingleTickerProviderStateMixin {
  static const int _barCount = 4;

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.playing) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant _EqualizerBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playing != oldWidget.playing) {
      if (widget.playing) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            for (var i = 0; i < _barCount; i++) ...[
              if (i > 0) const SizedBox(width: 3),
              _bar(i),
            ],
          ],
        );
      },
    );
  }

  Widget _bar(int index) {
    final phase = index / _barCount;
    final double t;
    if (widget.playing) {
      t = 0.5 + 0.5 * math.sin(2 * math.pi * (_controller.value + phase));
    } else {
      t = 0.45;
    }
    final height = 6 + 26 * t;
    return Container(
      width: 4,
      height: height,
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
