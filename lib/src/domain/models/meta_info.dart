import '../map_utils.dart';

/// A metadata block shown on a stream page (e.g. "This video has a
/// Creative Commons license").
class MetaInfo {
  const MetaInfo({
    this.title = '',
    this.content = '',
    this.urls = const [],
    this.urlTexts = const [],
  });

  final String title;
  final String content;
  final List<String> urls;
  final List<String> urlTexts;

  factory MetaInfo.fromMap(Map<dynamic, dynamic> map) => MetaInfo(
    title: asString(map['title']),
    content: asString(map['content']),
    urls: asStringList(map['urls']),
    urlTexts: asStringList(map['urlTexts']),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MetaInfo &&
          other.title == title &&
          other.content == content &&
          listEquals(other.urls, urls) &&
          listEquals(other.urlTexts, urlTexts);

  @override
  int get hashCode => Object.hash(
    title,
    content,
    Object.hashAll(urls),
    Object.hashAll(urlTexts),
  );

  @override
  String toString() => 'MetaInfo(title: $title, content: $content)';
}
