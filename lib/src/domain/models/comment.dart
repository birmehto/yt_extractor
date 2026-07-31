import '../map_utils.dart';

/// A single comment on a stream.
class Comment {
  const Comment({
    required this.id,
    required this.author,
    this.authorAvatar = '',
    this.commentText = '',
    this.likeCount = 0,
    this.textualLikeCount = '',
    this.textualPublishedTime = '',
    this.commentDate,
    this.isPinned = false,
    this.isHeartedByUploader = false,
    this.isEdited = false,
    this.isChannelOwner = false,
    this.isCreatorReply = false,
    this.isUploaderVerified = false,
    this.replyCount = 0,
  });

  final String id;
  final String author;
  final String authorAvatar;
  final String commentText;
  final int likeCount;

  /// Human-readable like count (e.g. "4.2K"), when provided by the extractor.
  final String textualLikeCount;

  /// Human-readable publish time (e.g. "2 months ago").
  final String textualPublishedTime;

  /// Exact publish date, when available.
  final DateTime? commentDate;

  final bool isPinned;
  final bool isHeartedByUploader;

  /// Whether the comment was edited after posting.
  final bool isEdited;

  /// Whether the comment was written by the channel owner.
  final bool isChannelOwner;

  /// Whether the uploader replied to this comment.
  final bool isCreatorReply;

  /// Whether the commenter is verified.
  final bool isUploaderVerified;

  /// Number of replies, when known.
  final int replyCount;

  factory Comment.fromMap(Map<dynamic, dynamic> map) => Comment(
    id: asString(map['id']),
    author: asString(map['author']),
    authorAvatar: asString(map['authorAvatar']),
    commentText: asString(map['commentText']),
    likeCount: asInt(map['likeCount']),
    textualLikeCount: asString(map['textualLikeCount']),
    textualPublishedTime: asString(map['textualPublishedTime']),
    commentDate: asDate(map['commentDate']),
    isPinned: asBool(map['isPinned']),
    isHeartedByUploader: asBool(map['isHeartedByUploader']),
    isEdited: asBool(map['isEdited']),
    isChannelOwner: asBool(map['isChannelOwner']),
    isCreatorReply: asBool(map['isCreatorReply']),
    isUploaderVerified: asBool(map['isUploaderVerified']),
    replyCount: asInt(map['replyCount']),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Comment &&
          other.id == id &&
          other.author == author &&
          other.authorAvatar == authorAvatar &&
          other.commentText == commentText &&
          other.likeCount == likeCount &&
          other.textualLikeCount == textualLikeCount &&
          other.textualPublishedTime == textualPublishedTime &&
          other.commentDate == commentDate &&
          other.isPinned == isPinned &&
          other.isHeartedByUploader == isHeartedByUploader &&
          other.isEdited == isEdited &&
          other.isChannelOwner == isChannelOwner &&
          other.isCreatorReply == isCreatorReply &&
          other.isUploaderVerified == isUploaderVerified &&
          other.replyCount == replyCount;

  @override
  int get hashCode => Object.hash(
    id,
    author,
    authorAvatar,
    commentText,
    likeCount,
    textualLikeCount,
    textualPublishedTime,
    commentDate,
    isPinned,
    isHeartedByUploader,
    isEdited,
    isChannelOwner,
    isCreatorReply,
    isUploaderVerified,
    replyCount,
  );

  @override
  String toString() => 'Comment(id: $id, author: $author, likes: $likeCount)';
}
