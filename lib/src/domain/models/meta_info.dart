import 'package:equatable/equatable.dart';
import '../map_utils.dart';

/// A metadata block shown on a stream page (e.g. "This video has a
/// Creative Commons license").
class MetaInfo extends Equatable {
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
  List<Object?> get props => [title, content, urls, urlTexts];

  @override
  String toString() => 'MetaInfo(title: $title, content: $content)';
}
