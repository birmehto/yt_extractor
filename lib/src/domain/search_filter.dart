/// Content filters accepted by the search extractor.
enum SearchFilter {
  all('all'),
  videos('videos'),
  channels('channels'),
  playlists('playlists'),
  musicSongs('music_songs'),
  musicVideos('music_videos'),
  musicAlbums('music_albums'),
  musicPlaylists('music_playlists'),
  musicArtists('music_artists');

  const SearchFilter(this.value);

  /// The identifier sent to the native extractor.
  final String value;
}
