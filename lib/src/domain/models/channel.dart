import 'package:equatable/equatable.dart';
import '../map_utils.dart';
import 'yt_image.dart';
import 'search_item.dart';

/// A content tab of a channel (Videos, Shorts, Live, Playlists, …).
///
/// Use [url] with `YtExtractor.getChannelTab` to extract the tab's
/// content.
class ChannelTab extends Equatable {
  const ChannelTab({required this.id, required this.url});

  /// Stable tab identifier (e.g. `videos`, `shorts`, `streams`).
  final String id;

  /// URL that loads this tab's content.
  final String url;

  factory ChannelTab.fromMap(Map<dynamic, dynamic> map) =>
      ChannelTab(id: asString(map['id']), url: asString(map['url']));

  @override
  List<Object?> get props => [id, url];

  @override
  String toString() => 'ChannelTab(id: $id, url: $url)';
}

/// A channel with its first page of content.
class ChannelInfo extends Equatable {
  const ChannelInfo({
    required this.name,
    required this.url,
    this.description = '',
    this.subscriberCount = -1,
    this.verified = false,
    this.avatars = const [],
    this.banners = const [],
    this.feedUrl,
    this.tabs = const [],
    required this.sessionId,
    this.items = const [],
    this.hasNext = false,
  });

  final String name;
  final String url;
  final String description;
  final int subscriberCount;
  final bool verified;
  final List<YtImage> avatars;
  final List<YtImage> banners;
  final String? feedUrl;

  /// The channel's content tabs (Videos, Shorts, Live, Playlists, …).
  final List<ChannelTab> tabs;

  /// Native session for the first page of content (empty when the channel
  /// has no tabs).
  final String sessionId;
  final List<SearchItem> items;
  final bool hasNext;

  String? get avatarUrl => avatars.isEmpty ? null : avatars.first.url;

  String? get bannerUrl => banners.isEmpty ? null : banners.first.url;

  factory ChannelInfo.fromMap(Map<dynamic, dynamic> map) => ChannelInfo(
    name: asString(map['name']),
    url: asString(map['url']),
    description: asString(map['description']),
    subscriberCount: asInt(map['subscriberCount'], -1),
    verified: asBool(map['verified']),
    avatars: asObjectList(map['avatars'], YtImage.fromMap),
    banners: asObjectList(map['banners'], YtImage.fromMap),
    feedUrl: asNullableString(map['feedUrl']),
    tabs: asObjectList(map['tabs'], ChannelTab.fromMap),
    sessionId: asString(map['sessionId']),
    items: asObjectList(map['items'], SearchItem.fromMap),
    hasNext: asBool(map['hasNext']),
  );

  @override
  List<Object?> get props => [
    name,
    url,
    description,
    subscriberCount,
    verified,
    avatars,
    banners,
    feedUrl,
    tabs,
    sessionId,
    items,
    hasNext,
  ];

  @override
  String toString() => 'ChannelInfo(name: $name, url: $url)';
}
