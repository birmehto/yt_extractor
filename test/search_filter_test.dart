import 'package:flutter_test/flutter_test.dart';
import 'package:yt_extractor/src/domain/search_filter.dart';

void main() {
  test('exposes every supported filter with its native value', () {
    expect(SearchFilter.values, [
      SearchFilter.all,
      SearchFilter.videos,
      SearchFilter.channels,
      SearchFilter.playlists,
      SearchFilter.musicSongs,
      SearchFilter.musicVideos,
      SearchFilter.musicAlbums,
      SearchFilter.musicPlaylists,
      SearchFilter.musicArtists,
    ]);
  });

  test('values match the identifiers sent to the extractor', () {
    expect(SearchFilter.all.value, 'all');
    expect(SearchFilter.videos.value, 'videos');
    expect(SearchFilter.channels.value, 'channels');
    expect(SearchFilter.playlists.value, 'playlists');
    expect(SearchFilter.musicSongs.value, 'music_songs');
    expect(SearchFilter.musicVideos.value, 'music_videos');
    expect(SearchFilter.musicAlbums.value, 'music_albums');
    expect(SearchFilter.musicPlaylists.value, 'music_playlists');
    expect(SearchFilter.musicArtists.value, 'music_artists');
  });
}
