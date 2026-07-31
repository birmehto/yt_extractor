import 'package:flutter_test/flutter_test.dart';
import 'package:yt_extractor/yt_extractor.dart';

void main() {
  group('StreamingServiceInfo', () {
    test('parses id, name and url', () {
      final service = StreamingServiceInfo.fromMap({
        'id': 0,
        'name': 'YouTube',
        'url': 'https://youtube.com/watch?v=x',
      });
      expect(service.id, 0);
      expect(service.name, 'YouTube');
      expect(service.url, 'https://youtube.com/watch?v=x');
    });

    test('defaults for sparse maps', () {
      final service = StreamingServiceInfo.fromMap(const {});
      expect(service.id, 0);
      expect(service.name, '');
      expect(service.url, '');
    });

    test('value equality', () {
      expect(
        StreamingServiceInfo.fromMap({'id': 0, 'name': 'YouTube', 'url': ''}),
        StreamingServiceInfo.fromMap({'id': 0, 'name': 'YouTube', 'url': ''}),
      );
      expect(
        StreamingServiceInfo.fromMap({'id': 0, 'name': 'YouTube', 'url': ''}),
        isNot(StreamingServiceInfo.fromMap({'id': 1, 'name': 'YouTube'})),
      );
    });
  });

  group('YtImage', () {
    test('parses url, width, height and resolution level', () {
      final image = YtImage.fromMap({
        'url': 'https://img',
        'width': 480,
        'height': 270,
        'resolutionLevel': 'MEDIUM',
      });
      expect(image.url, 'https://img');
      expect(image.width, 480);
      expect(image.height, 270);
      expect(image.resolutionLevel, 'MEDIUM');
    });

    test('value equality', () {
      expect(YtImage.fromMap({'url': 'a'}), YtImage.fromMap({'url': 'a'}));
      expect(
        YtImage.fromMap({'url': 'a'}),
        isNot(YtImage.fromMap({'url': 'b'})),
      );
    });
  });

  group('MetaInfo', () {
    test('parses title, content and url pairs', () {
      final meta = MetaInfo.fromMap({
        'title': 'note',
        'content': 'some content',
        'urls': ['https://x'],
        'urlTexts': ['x'],
      });
      expect(meta.title, 'note');
      expect(meta.content, 'some content');
      expect(meta.urls, ['https://x']);
      expect(meta.urlTexts, ['x']);
    });

    test('value equality', () {
      expect(
        MetaInfo.fromMap({
          'title': 't',
          'urls': ['u'],
        }),
        MetaInfo.fromMap({
          'title': 't',
          'urls': ['u'],
        }),
      );
      expect(
        MetaInfo.fromMap({
          'title': 't',
          'urls': ['u'],
        }),
        isNot(
          MetaInfo.fromMap({
            'title': 't',
            'urls': ['v'],
          }),
        ),
      );
    });
  });

  group('SearchItem', () {
    test('parses a stream result with dates', () {
      final item = SearchItem.fromMap({
        'infoType': 'stream',
        'name': 'Shape of You',
        'url': 'https://youtube.com/watch?v=JGwWNGJdvx8',
        'thumbnails': [
          {'url': 'https://i.ytimg.com/thumb.jpg', 'width': 480},
        ],
        'uploaderName': 'Ed Sheeran',
        'duration': 233,
        'viewCount': 5000,
        'textualUploadDate': '2 years ago',
        'uploadDate': 1700000000000,
      });

      expect(item.infoType, InfoType.stream);
      expect(item.name, 'Shape of You');
      expect(item.uploaderName, 'Ed Sheeran');
      expect(item.duration, 233);
      expect(item.thumbnailUrl, 'https://i.ytimg.com/thumb.jpg');
      expect(item.textualUploadDate, '2 years ago');
      expect(
        item.uploadDate,
        DateTime.fromMillisecondsSinceEpoch(1700000000000),
      );
    });

    test('handles channel and playlist info types', () {
      final channel = SearchItem.fromMap({
        'infoType': 'channel',
        'name': 'Ed Sheeran',
        'url': 'https://youtube.com/@edsheeran',
        'subscriberCount': 100,
        'verified': true,
      });
      expect(channel.infoType, InfoType.channel);
      expect(channel.subscriberCount, 100);
      expect(channel.verified, isTrue);

      final playlist = SearchItem.fromMap({
        'infoType': 'playlist',
        'name': 'Top Hits',
        'url': 'https://youtube.com/playlist?list=1',
        'streamCount': 50,
      });
      expect(playlist.infoType, InfoType.playlist);
      expect(playlist.streamCount, 50);
    });

    test('maps native LIVE and snake_case info types', () {
      expect(
        SearchItem.fromMap({
          'infoType': 'LIVE',
          'name': 'x',
          'url': 'u',
        }).infoType,
        InfoType.live,
      );
      expect(
        SearchItem.fromMap({
          'infoType': 'stream',
          'name': 'x',
          'url': 'u',
        }).infoType,
        InfoType.stream,
      );
    });

    test('maps unknown info types to InfoType.unknown', () {
      final item = SearchItem.fromMap({
        'infoType': 'bogus',
        'name': 'x',
        'url': 'https://x',
      });
      expect(item.infoType, InfoType.unknown);
    });

    test('value equality', () {
      expect(SearchItem.fromMap(_itemMap()), SearchItem.fromMap(_itemMap()));
      expect(
        SearchItem.fromMap(_itemMap()),
        isNot(SearchItem.fromMap({..._itemMap(), 'name': 'Other'})),
      );
      expect(
        SearchItem.fromMap(_itemMap()).hashCode,
        SearchItem.fromMap(_itemMap()).hashCode,
      );
    });
  });

  group('AudioStream', () {
    test('parses codec, bitrate, itag and dash indexes', () {
      final stream = AudioStream.fromMap({
        'id': 1,
        'url': 'a.mp4',
        'format': 'm4a',
        'averageBitrate': 160000,
        'bitrate': 160,
        'codec': 'opus',
        'itag': 140,
        'sampleRate': 44100,
        'isVbr': true,
        'manifestUrl': 'https://m',
        'quality': 'medium',
        'initStart': 1,
        'initEnd': 2,
        'indexStart': 3,
        'indexEnd': 4,
      });
      expect(stream.averageBitrate, 160000);
      expect(stream.codec, 'opus');
      expect(stream.itag, 140);
      expect(stream.isVbr, isTrue);
      expect(stream.indexEnd, 4);
    });

    test('defaults for sparse maps', () {
      final stream = AudioStream.fromMap(const {});
      expect(stream.id, 0);
      expect(stream.url, '');
      expect(stream.averageBitrate, 0);
      expect(stream.itag, -1);
      expect(stream.isVbr, isFalse);
    });

    test('value equality', () {
      expect(
        AudioStream.fromMap({'id': 1, 'url': 'a'}),
        AudioStream.fromMap({'id': 1, 'url': 'a'}),
      );
      expect(
        AudioStream.fromMap({'id': 1, 'url': 'a'}),
        isNot(AudioStream.fromMap({'id': 1, 'url': 'b'})),
      );
    });
  });

  group('VideoStream', () {
    test('parses resolution and fps', () {
      final stream = VideoStream.fromMap({
        'id': 3,
        'url': 'v.mp4',
        'resolution': '720p',
        'height': 720,
        'width': 1280,
        'fps': 60,
        'bitrate': 2500000,
      });
      expect(stream.resolution, '720p');
      expect(stream.height, 720);
      expect(stream.fps, 60);
      expect(stream.bitrate, 2500000);
    });

    test('value equality', () {
      expect(
        VideoStream.fromMap({'id': 1, 'url': 'a', 'height': 720}),
        VideoStream.fromMap({'id': 1, 'url': 'a', 'height': 720}),
      );
      expect(
        VideoStream.fromMap({'id': 1, 'url': 'a', 'height': 720}),
        isNot(VideoStream.fromMap({'id': 1, 'url': 'a', 'height': 1080})),
      );
    });
  });

  group('SubtitlesStream', () {
    test('parses language metadata', () {
      final subs = SubtitlesStream.fromMap({
        'url': 's.vtt',
        'format': 'vtt',
        'displayName': 'English',
        'code': 'en',
        'languageCode': 'en',
        'autoGenerated': true,
      });
      expect(subs.displayName, 'English');
      expect(subs.languageCode, 'en');
      expect(subs.autoGenerated, isTrue);
    });

    test('value equality', () {
      expect(
        SubtitlesStream.fromMap({'url': 'a', 'languageCode': 'en'}),
        SubtitlesStream.fromMap({'url': 'a', 'languageCode': 'en'}),
      );
      expect(
        SubtitlesStream.fromMap({'url': 'a', 'languageCode': 'en'}),
        isNot(SubtitlesStream.fromMap({'url': 'a', 'languageCode': 'fr'})),
      );
    });
  });

  group('StreamSegment', () {
    test('parses chapter fields', () {
      final segment = StreamSegment.fromMap({
        'title': 'Chorus',
        'startTimeSeconds': 90,
        'url': 'https://youtube.com/watch?v=x&t=90',
        'previewUrl': 'https://i.ytimg.com/seg.jpg',
        'channelName': 'Ed Sheeran',
      });
      expect(segment.title, 'Chorus');
      expect(segment.startTimeSeconds, 90);
      expect(segment.url, 'https://youtube.com/watch?v=x&t=90');
      expect(segment.previewUrl, 'https://i.ytimg.com/seg.jpg');
      expect(segment.channelName, 'Ed Sheeran');
    });

    test('defaults for sparse maps', () {
      final segment = StreamSegment.fromMap(const {});
      expect(segment.title, '');
      expect(segment.startTimeSeconds, 0);
      expect(segment.url, '');
      expect(segment.previewUrl, '');
      expect(segment.channelName, '');
    });

    test('value equality', () {
      expect(
        StreamSegment.fromMap({'title': 'Intro', 'startTimeSeconds': 0}),
        StreamSegment.fromMap({'title': 'Intro', 'startTimeSeconds': 0}),
      );
      expect(
        StreamSegment.fromMap({'title': 'Intro', 'startTimeSeconds': 0}),
        isNot(StreamSegment.fromMap({'title': 'Intro', 'startTimeSeconds': 5})),
      );
    });
  });

  group('StreamInfo', () {
    test('picks the best audio and video streams', () {
      final info = StreamInfo.fromMap({
        ..._streamMap(),
        'audioStreams': [
          {'id': 1, 'url': 'a.mp4', 'averageBitrate': 70000},
          {'id': 2, 'url': 'b.mp4', 'averageBitrate': 160000},
          {'id': 3, 'url': 'c.mp4', 'averageBitrate': 90000},
        ],
        'videoStreams': [
          {'id': 4, 'url': 'sd.mp4', 'resolution': '360p', 'height': 360},
          {'id': 5, 'url': 'hd.mp4', 'resolution': '720p', 'height': 720},
        ],
      });

      expect(info.bestAudioStream?.id, 2);
      expect(info.bestVideoStream?.id, 5);
      expect(info.audioStreams.length, 3);
    });

    test('bestVideoStream ignores video-only streams', () {
      final info = StreamInfo.fromMap({
        ..._streamMap(),
        'videoStreams': [
          {'id': 1, 'url': 'a.mp4', 'resolution': '360p', 'height': 360},
        ],
        'videoOnlyStreams': [
          {'id': 2, 'url': 'b.mp4', 'resolution': '2160p', 'height': 2160},
        ],
      });
      expect(info.bestVideoStream?.id, 1);
      expect(info.videoOnlyStreams.single.height, 2160);
    });

    test('returns null best-streams when none exist', () {
      final info = StreamInfo.fromMap(const {});
      expect(info.bestAudioStream, isNull);
      expect(info.bestVideoStream, isNull);
    });

    test('maps every stream type', () {
      for (final (name, expected) in [
        ('none', StreamType.none),
        ('video_stream', StreamType.videoStream),
        ('audio_stream', StreamType.audioStream),
        ('live_stream', StreamType.liveStream),
        ('audio_live_stream', StreamType.audioLiveStream),
        ('unknown', StreamType.unknown),
      ]) {
        final info = StreamInfo.fromMap({..._streamMap(), 'streamType': name});
        expect(info.streamType, expected, reason: name);
      }
    });

    test('maps unrecognized stream types to unknown', () {
      final info = StreamInfo.fromMap({..._streamMap(), 'streamType': 'bogus'});
      expect(info.streamType, StreamType.unknown);
    });

    test('defaults to empty/null-safe values for sparse maps', () {
      final info = StreamInfo.fromMap(const {});
      expect(info.id, '');
      expect(info.duration, 0);
      expect(info.viewCount, -1);
      expect(info.audioStreams, isEmpty);
      expect(info.thumbnails, isEmpty);
      expect(info.streamType, StreamType.unknown);
      expect(info.bestAudioStream, isNull);
      expect(info.relatedStreams, isEmpty);
      expect(info.metaInfo, isEmpty);
      expect(info.uploadDate, isNull);
    });

    test('value equality compares structured fields', () {
      expect(
        StreamInfo.fromMap(_streamMap()),
        StreamInfo.fromMap(_streamMap()),
      );
      expect(
        StreamInfo.fromMap(_streamMap()),
        isNot(StreamInfo.fromMap({..._streamMap(), 'name': 'Another Song'})),
      );
      expect(
        StreamInfo.fromMap(_streamMap()).hashCode,
        StreamInfo.fromMap(_streamMap()).hashCode,
      );
    });

    test('value equality includes nested streams', () {
      expect(
        StreamInfo.fromMap(_streamMap()),
        isNot(
          StreamInfo.fromMap({
            ..._streamMap(),
            'audioStreams': [
              {'id': 9, 'url': 'z.mp4', 'averageBitrate': 1},
            ],
          }),
        ),
      );
    });
  });

  group('Comment', () {
    test('parses pinned and hearted flags plus extras', () {
      final pinned = Comment.fromMap({
        'id': 'c1',
        'commentText': 'top',
        'likeCount': 42,
        'textualLikeCount': '4.2K',
        'isPinned': true,
        'isHeartedByUploader': false,
        'isEdited': true,
        'isChannelOwner': false,
        'isCreatorReply': true,
        'isUploaderVerified': true,
        'replyCount': 7,
      });
      expect(pinned.isPinned, isTrue);
      expect(pinned.isHeartedByUploader, isFalse);
      expect(pinned.commentText, 'top');
      expect(pinned.likeCount, 42);
      expect(pinned.textualLikeCount, '4.2K');
      expect(pinned.isEdited, isTrue);
      expect(pinned.isCreatorReply, isTrue);
      expect(pinned.isUploaderVerified, isTrue);
      expect(pinned.replyCount, 7);
    });

    test('parses the comment date', () {
      final comment = Comment.fromMap({
        'id': 'c1',
        'commentDate': 1700000000000,
      });
      expect(
        comment.commentDate,
        DateTime.fromMillisecondsSinceEpoch(1700000000000),
      );
    });

    test('defaults for sparse maps', () {
      final comment = Comment.fromMap(const {});
      expect(comment.id, '');
      expect(comment.commentText, '');
      expect(comment.likeCount, 0);
      expect(comment.isPinned, isFalse);
      expect(comment.commentDate, isNull);
      expect(comment.replyCount, 0);
    });

    test('value equality', () {
      expect(Comment.fromMap(_commentMap()), Comment.fromMap(_commentMap()));
      expect(
        Comment.fromMap(_commentMap()),
        isNot(Comment.fromMap({..._commentMap(), 'replyCount': 99})),
      );
    });
  });

  group('ChannelTab', () {
    test('parses id and url', () {
      final tab = ChannelTab.fromMap({
        'id': 'videos',
        'url': 'https://youtube.com/@x/videos',
      });
      expect(tab.id, 'videos');
      expect(tab.url, 'https://youtube.com/@x/videos');
    });

    test('value equality', () {
      expect(
        ChannelTab.fromMap({'id': 'a', 'url': 'u'}),
        ChannelTab.fromMap({'id': 'a', 'url': 'u'}),
      );
      expect(
        ChannelTab.fromMap({'id': 'a', 'url': 'u'}),
        isNot(ChannelTab.fromMap({'id': 'b', 'url': 'u'})),
      );
    });
  });

  group('ChannelInfo', () {
    test('parses tabs and content', () {
      final info = ChannelInfo.fromMap({
        'name': 'Ed Sheeran',
        'url': 'https://youtube.com/@edsheeran',
        'description': 'desc',
        'subscriberCount': 100,
        'verified': true,
        'avatars': [
          {'url': 'https://avatar'},
        ],
        'banners': [
          {'url': 'https://banner'},
        ],
        'feedUrl': 'https://feed',
        'tabs': [
          {'id': 'shorts', 'url': 'https://youtube.com/@edsheeran/shorts'},
        ],
        'sessionId': 'ch1',
        'items': [
          {'infoType': 'stream', 'name': 'Perfect', 'url': 'https://v/1'},
        ],
        'hasNext': true,
      });

      expect(info.tabs.single.id, 'shorts');
      expect(info.sessionId, 'ch1');
      expect(info.items.single.name, 'Perfect');
      expect(info.hasNext, isTrue);
      expect(info.verified, isTrue);
      expect(info.avatarUrl, 'https://avatar');
      expect(info.bannerUrl, 'https://banner');
    });

    test('defaults for sparse maps', () {
      final info = ChannelInfo.fromMap(const {});
      expect(info.name, '');
      expect(info.subscriberCount, -1);
      expect(info.sessionId, '');
      expect(info.items, isEmpty);
      expect(info.tabs, isEmpty);
      expect(info.avatarUrl, isNull);
    });

    test('value equality', () {
      expect(
        ChannelInfo.fromMap(_channelMap()),
        ChannelInfo.fromMap(_channelMap()),
      );
      expect(
        ChannelInfo.fromMap(_channelMap()),
        isNot(ChannelInfo.fromMap({..._channelMap(), 'verified': false})),
      );
    });
  });

  group('PlaylistInfo', () {
    test('parses description and uploader', () {
      final playlist = PlaylistInfo.fromMap({
        'name': 'Top Hits',
        'uploaderName': 'Ed',
        'uploaderAvatar': 'https://avatar',
        'streamCount': 50,
        'description': 'Best of',
        'thumbnails': [
          {'url': 'https://thumb'},
        ],
      });
      expect(playlist.streamCount, 50);
      expect(playlist.description, 'Best of');
      expect(playlist.uploaderName, 'Ed');
      expect(playlist.thumbnailUrl, 'https://thumb');
    });

    test('defaults for sparse maps', () {
      final playlist = PlaylistInfo.fromMap(const {});
      expect(playlist.name, '');
      expect(playlist.streamCount, -1);
      expect(playlist.sessionId, '');
      expect(playlist.items, isEmpty);
      expect(playlist.thumbnailUrl, isNull);
    });

    test('value equality', () {
      expect(
        PlaylistInfo.fromMap(_playlistMap()),
        PlaylistInfo.fromMap(_playlistMap()),
      );
      expect(
        PlaylistInfo.fromMap(_playlistMap()),
        isNot(PlaylistInfo.fromMap({..._playlistMap(), 'streamCount': 1})),
      );
    });
  });

  group('KioskInfo', () {
    test('parses id and name', () {
      final kiosk = KioskInfo.fromMap({'id': 'Trending', 'name': 'Trending'});
      expect(kiosk.id, 'Trending');
      expect(kiosk.name, 'Trending');
    });

    test('value equality', () {
      expect(
        KioskInfo.fromMap({'id': 'a', 'name': 'A'}),
        KioskInfo.fromMap({'id': 'a', 'name': 'A'}),
      );
      expect(
        KioskInfo.fromMap({'id': 'a', 'name': 'A'}),
        isNot(KioskInfo.fromMap({'id': 'b', 'name': 'A'})),
      );
    });
  });

  group('PagedResults', () {
    test('parses items and pagination flags', () {
      final results = PagedResults.fromMap({
        'sessionId': 's1',
        'hasNext': true,
        'items': [
          {'infoType': 'stream', 'name': 'A', 'url': 'https://a'},
        ],
      }, SearchItem.fromMap);
      expect(results.sessionId, 's1');
      expect(results.hasNext, isTrue);
      expect(results.items.single.name, 'A');
    });

    test('parses comments through a typed parser', () {
      final results = PagedResults.fromMap({
        'sessionId': 'c1',
        'hasNext': false,
        'items': [
          {'id': 'c1', 'commentText': 'hi'},
        ],
      }, Comment.fromMap);
      expect(results.items.single, isA<Comment>());
      expect(results.items.single.commentText, 'hi');
    });

    test('value equality', () {
      expect(
        PagedResults.fromMap({
          'sessionId': 's',
          'hasNext': false,
          'items': [],
        }, SearchItem.fromMap),
        PagedResults.fromMap({
          'sessionId': 's',
          'hasNext': false,
          'items': [],
        }, SearchItem.fromMap),
      );
      expect(
        PagedResults.fromMap({
          'sessionId': 's',
          'hasNext': false,
          'items': [],
        }, SearchItem.fromMap),
        isNot(
          PagedResults.fromMap({
            'sessionId': 't',
            'hasNext': false,
            'items': [],
          }, SearchItem.fromMap),
        ),
      );
    });

    test('toString summarizes the page', () {
      final results = PagedResults.fromMap({
        'sessionId': 's',
        'hasNext': true,
        'items': [],
      }, SearchItem.fromMap);
      expect(results.toString(), contains('items: 0'));
      expect(results.toString(), contains('hasNext: true'));
    });
  });
}

Map<String, dynamic> _itemMap() => {
  'infoType': 'stream',
  'name': 'Shape of You',
  'url': 'https://youtube.com/watch?v=JGwWNGJdvx8',
  'thumbnails': [
    {'url': 'https://i.ytimg.com/thumb.jpg', 'width': 480},
  ],
  'uploaderName': 'Ed Sheeran',
  'duration': 233,
  'viewCount': 5000,
  'textualUploadDate': '2 years ago',
  'uploadDate': 1700000000000,
};

Map<String, dynamic> _streamMap() => {
  'id': 'JGwWNGJdvx8',
  'name': 'Shape of You',
  'originalUrl': 'https://youtube.com/watch?v=JGwWNGJdvx8',
  'url': 'https://youtube.com/watch?v=JGwWNGJdvx8',
  'streamType': 'audio_stream',
  'duration': 233,
  'audioStreams': [
    {'id': 1, 'url': 'a.mp4', 'averageBitrate': 70000},
  ],
};

Map<String, dynamic> _commentMap() => {
  'id': 'c1',
  'author': 'fan',
  'commentText': 'nice',
  'likeCount': 42,
  'textualLikeCount': '42',
  'textualPublishedTime': '3 days ago',
  'commentDate': 1700000000000,
  'isPinned': true,
  'isHeartedByUploader': true,
  'isEdited': false,
  'isChannelOwner': false,
  'isCreatorReply': false,
  'isUploaderVerified': false,
  'replyCount': 3,
};

Map<String, dynamic> _channelMap() => {
  'name': 'Ed Sheeran',
  'url': 'https://youtube.com/@edsheeran',
  'description': 'desc',
  'subscriberCount': 100,
  'verified': true,
  'avatars': [
    {'url': 'https://avatar'},
  ],
  'banners': [
    {'url': 'https://banner'},
  ],
  'feedUrl': 'https://feed',
  'tabs': [
    {'id': 'shorts', 'url': 'https://youtube.com/@edsheeran/shorts'},
  ],
  'sessionId': 'ch1',
  'items': [
    {'infoType': 'stream', 'name': 'Perfect', 'url': 'https://v/1'},
  ],
  'hasNext': true,
};

Map<String, dynamic> _playlistMap() => {
  'name': 'Top Hits',
  'url': 'https://youtube.com/playlist?list=1',
  'uploaderName': 'Ed',
  'uploaderAvatar': 'https://avatar',
  'streamCount': 50,
  'description': 'Best of',
  'thumbnails': [
    {'url': 'https://thumb'},
  ],
  'sessionId': 'p1',
  'items': [
    {'infoType': 'stream', 'name': 'Perfect', 'url': 'https://v/1'},
  ],
  'hasNext': true,
};
