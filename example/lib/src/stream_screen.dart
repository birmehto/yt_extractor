import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yt_extractor/yt_extractor.dart';

import '../widgets/audio_player_widget.dart';
import '../widgets/result_tile.dart';
import '../widgets/section_header.dart';
import '../widgets/thumb_image.dart';
import '../widgets/video_player_widget.dart';
import 'extractor.dart';
import 'format.dart';
import 'log.dart';

/// Shows full metadata for a stream, its audio/video streams with playback
/// controls, and the related-videos rail.
class StreamScreen extends StatefulWidget {
  const StreamScreen({super.key, required this.url});

  static const String route = '/stream';

  final String url;

  @override
  State<StreamScreen> createState() => _StreamScreenState();
}

class _StreamScreenState extends State<StreamScreen> {
  StreamInfo? _info;
  List<SearchItem> _related = const [];
  bool _loading = true;
  String? _error;
  bool _relatedLoading = true;

  late final AudioPlayer _player;
  String? _playingUrl;
  bool _isPlaying = false;
  String? _videoUrl;
  String? _videoName;

  @override
  void initState() {
    super.initState();
    Log.debug('StreamScreen', 'opened ${widget.url}');
    _player = AudioPlayer();
    _player.playerStateStream.listen((state) {
      if (!mounted) return;
      if (_isPlaying != state.playing) {
        setState(() => _isPlaying = state.playing);
      }
    });
    _load();
    _loadRelated();
  }

  @override
  void dispose() {
    Log.debug('StreamScreen', 'dispose');
    _player.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      Log.info('StreamScreen', 'loading stream info for ${widget.url}');
      final info = await extractor.getStreamInfo(
        widget.url,
        includeRelated: true,
      );
      Log.info(
        'StreamScreen',
        'loaded "${info.name}" (${info.audioStreams.length} audio, '
            '${info.videoStreams.length} video streams, ${info.segments.length} segments)',
      );
      if (!mounted) return;
      setState(() {
        _info = info;
        _loading = false;
      });
    } catch (e) {
      Log.error('StreamScreen', 'load stream info failed', e);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '$e';
      });
    }
  }

  Future<void> _loadRelated() async {
    try {
      Log.debug('StreamScreen', 'loading related streams');
      final related = await extractor.getRelatedStreams(widget.url);
      Log.info('StreamScreen', 'loaded ${related.length} related streams');
      if (!mounted) return;
      setState(() {
        _related = related;
        _relatedLoading = false;
      });
    } catch (e) {
      Log.error('StreamScreen', 'load related failed', e);
      if (!mounted) return;
      setState(() => _relatedLoading = false);
    }
  }

  Future<void> _toggleAudio(AudioStream stream) async {
    try {
      if (_playingUrl == stream.url) {
        if (_isPlaying) {
          Log.debug('StreamScreen', 'pausing audio ${stream.quality}');
          await _player.pause();
        } else {
          await _player.play();
        }
        return;
      }
      Log.info(
        'StreamScreen',
        'playing audio ${stream.quality} ${stream.codec ?? ''} '
            '${stream.averageBitrate}kbps',
      );
      _playingUrl = stream.url;
      await _player.setUrl(stream.url);
      await _player.play();
    } catch (e) {
      Log.error('StreamScreen', 'audio playback failed', e);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Playback failed: $e')));
    }
  }

  Future<void> _stopAudio() async {
    Log.debug('StreamScreen', 'stopping audio');
    _playingUrl = null;
    _isPlaying = false;
    await _player.stop();
  }

  Future<void> _playVideo(VideoStream stream) async {
    final label =
        '${stream.resolution} ${stream.fps > 0 ? '${stream.fps}fps' : ''}'
            .trim();
    Log.info('StreamScreen', 'playing video inline $label');
    await _stopAudio();
    if (!mounted) return;
    setState(() {
      _videoUrl = stream.url;
      _videoName = label;
    });
  }

  Future<void> _stopVideo() async {
    Log.debug('StreamScreen', 'stopping video');
    if (!mounted) return;
    setState(() {
      _videoUrl = null;
      _videoName = null;
    });
  }

  Future<void> _openExternal(String url) async {
    final uri = Uri.parse(url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No external player found')));
    }
  }

  Future<void> _openVideo(VideoStream stream) => _openExternal(stream.url);

  void _openRelated(SearchItem item) {
    Navigator.of(context).pushNamed(StreamScreen.route, arguments: item.url);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Stream')),
      body: _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)),
      );
    }
    final info = _info!;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildDetail(theme, info)),
        const SliverToBoxAdapter(child: SectionHeader('Related')),
        if (_relatedLoading)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          )
        else
          SliverList.builder(
            itemCount: _related.length,
            itemBuilder: (context, index) {
              final item = _related[index];
              return ResultTile(item: item, onTap: () => _openRelated(item));
            },
          ),
      ],
    );
  }

  Widget _buildDetail(ThemeData theme, StreamInfo info) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_videoUrl != null) ...[
          Container(
            color: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.videocam, color: Colors.white70, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _videoName ?? 'Now playing',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                IconButton(
                  tooltip: 'Open externally',
                  icon: const Icon(Icons.open_in_new, color: Colors.white70),
                  onPressed: () => _openExternal(_videoUrl!),
                ),
                IconButton(
                  tooltip: 'Stop video',
                  icon: const Icon(Icons.close, color: Colors.white70),
                  onPressed: _stopVideo,
                ),
              ],
            ),
          ),
          VideoPlayerWidget(url: _videoUrl!),
        ] else
          ThumbImage(
            url: info.thumbnailUrl,
            width: double.infinity,
            height: 200,
            borderRadius: 0,
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                info.name,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ThumbImage(
                    url: info.uploaderAvatarUrl.isEmpty
                        ? null
                        : info.uploaderAvatarUrl,
                    width: 32,
                    height: 32,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      info.uploaderName,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                [
                  if (info.viewCount >= 0)
                    '${formatCount(info.viewCount)} views',
                  if (info.likeCount >= 0)
                    '${formatCount(info.likeCount)} likes',
                  if (info.duration > 0) formatDuration(info.duration),
                  if (info.textualUploadDate.isNotEmpty) info.textualUploadDate,
                ].join(' • '),
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              if (_playingUrl != null) ...[
                AudioPlayerWidget(
                  player: _player,
                  title: info.name,
                  subtitle:
                      '${_playingUrl == info.bestAudioStream?.url ? 'Best quality' : 'Audio stream'} • ${info.uploaderName}',
                  onStop: _stopAudio,
                ),
                const SizedBox(height: 12),
              ],
              if (info.bestAudioStream != null)
                OutlinedButton.icon(
                  onPressed: () {
                    _toggleAudio(info.bestAudioStream!);
                    setState(() {});
                  },
                  icon: const Icon(Icons.headphones),
                  label: Text(
                    'Play audio (${info.bestAudioStream!.averageBitrate} kbps)',
                  ),
                ),
            ],
          ),
        ),
        if (info.audioStreams.isNotEmpty) ...[
          const SectionHeader('Audio streams'),
          for (final stream in info.audioStreams)
            ListTile(
              dense: true,
              leading: const Icon(Icons.music_note),
              title: Text(
                '${stream.quality.isEmpty ? 'Audio' : stream.quality} '
                        '${stream.format ?? ''}'
                    .trim(),
              ),
              subtitle: Text(
                '${stream.averageBitrate} kbps${stream.codec != null ? ' • ${stream.codec}' : ''}',
              ),
              trailing: IconButton(
                icon: Icon(
                  _playingUrl == stream.url && _isPlaying
                      ? Icons.pause_circle
                      : Icons.play_circle_outline,
                ),
                onPressed: () {
                  _toggleAudio(stream);
                  setState(() {});
                },
              ),
            ),
        ],
        if (info.videoStreams.isNotEmpty) ...[
          const SectionHeader('Video streams'),
          for (final stream in info.videoStreams)
            ListTile(
              dense: true,
              leading: Icon(
                _videoUrl == stream.url ? Icons.smart_display : Icons.movie,
              ),
              title: Text(
                '${stream.resolution} ${stream.fps > 0 ? '${stream.fps}fps' : ''}'
                        ''
                    .trim(),
              ),
              subtitle: Text(
                '${stream.format ?? ''}${stream.codec != null ? ' • ${stream.codec}' : ''}',
              ),
              trailing: IconButton(
                tooltip: 'Open externally',
                icon: const Icon(Icons.open_in_new),
                onPressed: () => _openVideo(stream),
              ),
              onTap: () => _playVideo(stream),
            ),
        ],
        if (info.description.isNotEmpty) ...[
          const SectionHeader('Description'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(info.description),
          ),
        ],
      ],
    );
  }
}
