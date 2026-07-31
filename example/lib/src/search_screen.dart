import 'package:flutter/material.dart';
import 'package:yt_extractor/yt_extractor.dart';

import '../widgets/result_tile.dart';
import 'extractor.dart';
import 'log.dart';
import 'result_screen.dart';
import 'stream_screen.dart';

/// Full-text search with content filters, autocomplete suggestions and
/// infinite pagination.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.query});

  final String query;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

const Map<SearchFilter, String> _filterLabels = {
  SearchFilter.all: 'All',
  SearchFilter.videos: 'Videos',
  SearchFilter.channels: 'Channels',
  SearchFilter.playlists: 'Playlists',
  SearchFilter.musicSongs: 'Music songs',
  SearchFilter.musicVideos: 'Music videos',
  SearchFilter.musicAlbums: 'Music albums',
  SearchFilter.musicPlaylists: 'Music playlists',
  SearchFilter.musicArtists: 'Music artists',
};

class _SearchScreenState extends State<SearchScreen> {
  static final List<SearchFilter> _filters = _filterLabels.keys.toList();
  late final TextEditingController _controller;
  SearchFilter _filter = SearchFilter.all;

  List<SearchItem> _items = const [];
  List<String> _suggestions = const [];
  String _sessionId = '';
  bool _hasNext = false;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.query);
    _scroll.addListener(_maybeLoadMore);
    WidgetsBinding.instance.addPostFrameCallback((_) => _search());
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();
    Log.info('SearchScreen', 'searching "$query" filter=${_filter.name}');
    setState(() {
      _loading = true;
      _error = null;
      _items = const [];
      _suggestions = const [];
    });
    try {
      final results = await extractor.search(query, filter: _filter);
      Log.info(
        'SearchScreen',
        'got ${results.items.length} results '
            '(hasNext=${results.hasNext})',
      );
      _loadSuggestions(query);
      if (!mounted) return;
      setState(() {
        _items = results.items;
        _sessionId = results.sessionId;
        _hasNext = results.hasNext;
        _loading = false;
      });
    } catch (e) {
      Log.error('SearchScreen', 'search failed', e);
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '$e';
      });
    }
  }

  Future<void> _loadSuggestions(String query) async {
    try {
      final suggestions = await extractor.getSuggestions(query);
      Log.debug('SearchScreen', 'got ${suggestions.length} suggestions');
      if (!mounted) return;
      setState(() => _suggestions = suggestions);
    } catch (e) {
      Log.debug('SearchScreen', 'suggestions unavailable: $e');
      // Suggestions are best-effort; ignore failures.
    }
  }

  void _maybeLoadMore() {
    if (_scroll.position.pixels < _scroll.position.maxScrollExtent - 300) {
      return;
    }
    _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasNext || _sessionId.isEmpty) return;
    setState(() => _loadingMore = true);
    try {
      Log.debug('SearchScreen', 'loading more');
      final next = await extractor.loadMore(_sessionId);
      Log.debug(
        'SearchScreen',
        'appended ${next.items.length} items (hasNext=${next.hasNext})',
      );
      if (!mounted) return;
      setState(() {
        _items = [..._items, ...next.items];
        _sessionId = next.sessionId;
        _hasNext = next.hasNext;
        _loadingMore = false;
      });
    } catch (e) {
      Log.error('SearchScreen', 'load more failed', e);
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

  void _onSuggestion(String suggestion) {
    _controller.text = suggestion;
    _search();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Search YouTube…',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => _controller.clear(),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                return ChoiceChip(
                  label: Text(_filterLabels[filter]!),
                  selected: _filter == filter,
                  onSelected: (_) {
                    setState(() => _filter = filter);
                    _search();
                  },
                );
              },
            ),
          ),
          if (_suggestions.isNotEmpty)
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                itemCount: _suggestions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final suggestion = _suggestions[index];
                  return ActionChip(
                    avatar: const Icon(Icons.search, size: 18),
                    label: Text(suggestion),
                    onPressed: () => _onSuggestion(suggestion),
                  );
                },
              ),
            ),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildResults() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!),
              const SizedBox(height: 12),
              FilledButton(onPressed: _search, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (_items.isEmpty) {
      return const Center(child: Text('No results'));
    }
    return ListView.builder(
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
    );
  }
}
