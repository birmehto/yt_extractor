import 'package:flutter/material.dart';
import 'package:yt_extractor/yt_extractor.dart';
import 'package:yt_extractor_example/src/stream_screen.dart';

import '../widgets/result_tile.dart';
import '../widgets/section_header.dart';
import '../widgets/thumb_image.dart';
import 'extractor.dart';
import 'format.dart';
import 'log.dart';

/// A detail screen for a channel or playlist: header, description and the
/// first page of content with "load more".
class EntityScreen extends StatefulWidget {
  const EntityScreen({super.key, required this.item});

  final SearchItem item;

  @override
  State<EntityScreen> createState() => _EntityScreenState();
}

class _EntityScreenState extends State<EntityScreen> {
  ChannelInfo? _channel;
  PlaylistInfo? _playlist;
  List<ChannelTab> _tabs = const [];
  List<SearchItem> _items = const [];
  String _sessionId = '';
  bool _hasNext = false;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  bool get _isChannel => widget.item.infoType == InfoType.channel;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (_isChannel) {
        Log.info('EntityScreen', 'loading channel ${widget.item.url}');
        final channel = await extractor.getChannel(widget.item.url);
        _channel = channel;
        _tabs = channel.tabs;
        _items = channel.items;
        _sessionId = channel.sessionId;
        _hasNext = channel.hasNext;
        Log.info(
          'EntityScreen',
          'channel "${channel.name}" — ${channel.items.length} items',
        );
      } else {
        Log.info('EntityScreen', 'loading playlist ${widget.item.url}');
        final playlist = await extractor.getPlaylist(widget.item.url);
        _playlist = playlist;
        _items = playlist.items;
        _sessionId = playlist.sessionId;
        _hasNext = playlist.hasNext;
        Log.info(
          'EntityScreen',
          'playlist "${playlist.name}" — ${playlist.items.length} items',
        );
      }
      if (!mounted) return;
      setState(() => _loading = false);
    } catch (e) {
      Log.error('EntityScreen', 'load failed', e);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '$e';
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasNext || _sessionId.isEmpty) return;
    setState(() => _loadingMore = true);
    try {
      Log.debug('EntityScreen', 'loading more');
      final next = await extractor.loadMore(_sessionId);
      if (!mounted) return;
      setState(() {
        _items = [..._items, ...next.items];
        _sessionId = next.sessionId;
        _hasNext = next.hasNext;
        _loadingMore = false;
      });
    } catch (e) {
      Log.error('EntityScreen', 'load more failed', e);
      if (!mounted) return;
      setState(() {
        _loadingMore = false;
        _error = '$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isChannel ? 'Channel' : 'Playlist')),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)),
      );
    }
    final header = _isChannel ? _channelHeader() : _playlistHeader();
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        ?header,
        if (_tabs.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tab in _tabs)
                  ActionChip(
                    label: Text(tab.id),
                    onPressed: () => _openTab(tab),
                  ),
              ],
            ),
          ),
        const SectionHeader('Content'),
        for (final item in _items) ResultTile(item: item),
        if (_loadingMore)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (_hasNext)
          Center(
            child: TextButton(
              onPressed: _loadMore,
              child: const Text('Load more'),
            ),
          ),
        if (_items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No items')),
          ),
      ],
    );
  }

  Future<void> _openTab(ChannelTab tab) async {
    try {
      final page = await extractor.getChannelTab(tab.url);
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ResultListScreen(
            title: tab.id,
            firstPage: page,
            loadMore: extractor.loadMore,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Widget? _channelHeader() {
    final channel = _channel!;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ThumbImage(url: channel.avatarUrl, width: 72, height: 72),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      channel.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${formatCount(channel.subscriberCount)} subscribers'
                      '${channel.verified ? ' • verified' : ''}',
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (channel.description.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(channel.description),
          ],
        ],
      ),
    );
  }

  Widget? _playlistHeader() {
    final playlist = _playlist!;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ThumbImage(url: playlist.thumbnailUrl, width: 120, height: 68),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      playlist.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${playlist.uploaderName}'
                      '${playlist.streamCount > 0 ? ' • ${playlist.streamCount} videos' : ''}',
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (playlist.description.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(playlist.description),
          ],
        ],
      ),
    );
  }
}

/// A generic paginated list of search results.
class ResultListScreen extends StatefulWidget {
  const ResultListScreen({
    super.key,
    required this.title,
    required this.firstPage,
    this.loadMore,
  });

  final String title;
  final PagedResults<SearchItem> firstPage;
  final Future<PagedResults<SearchItem>> Function(String sessionId)? loadMore;

  @override
  State<ResultListScreen> createState() => _ResultListScreenState();
}

class _ResultListScreenState extends State<ResultListScreen> {
  late final List<SearchItem> _items;
  late String _sessionId;
  late bool _hasNext;
  bool _loadingMore = false;
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _items = List.of(widget.firstPage.items);
    _sessionId = widget.firstPage.sessionId;
    _hasNext = widget.firstPage.hasNext;
    _scroll.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    if (_scroll.position.pixels < _scroll.position.maxScrollExtent - 300) {
      return;
    }
    _loadMore();
  }

  Future<void> _loadMore() async {
    final loadMore = widget.loadMore;
    if (loadMore == null || _loadingMore || !_hasNext || _sessionId.isEmpty) {
      return;
    }
    setState(() => _loadingMore = true);
    try {
      Log.debug('ResultListScreen', 'loading more for ${widget.title}');
      final next = await loadMore(_sessionId);
      Log.debug(
        'ResultListScreen',
        'appended ${next.items.length} items (hasNext=${next.hasNext})',
      );
      if (!mounted) return;
      setState(() {
        _items.addAll(next.items);
        _sessionId = next.sessionId;
        _hasNext = next.hasNext;
        _loadingMore = false;
      });
    } catch (e) {
      Log.error('ResultListScreen', 'load more failed', e);
      if (!mounted) return;
      setState(() => _loadingMore = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  void _open(SearchItem item) {
    if (item.infoType == InfoType.stream || item.infoType == InfoType.live) {
      Navigator.of(context).pushNamed(StreamScreen.route, arguments: item.url);
      return;
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => EntityScreen(item: item)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView.builder(
        controller: _scroll,
        itemCount: _items.length + (_loadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _items.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final item = _items[index];
          return ResultTile(item: item, onTap: () => _open(item));
        },
      ),
    );
  }
}
