import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
part 'posts_models.g.dart';

@JsonSerializable()
class Post {
  String id;
  String ownerId;
  String ownerName;
  String ownerImgUrl;
  String content;
  @TimestampConverter()
  DateTime date;
  @JsonKey(defaultValue: 0)
  int likesCount;
  @JsonKey(defaultValue: '')
  String postImgUrl;
  @JsonKey(defaultValue: 0)
  int commentCount;

  Post({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.ownerImgUrl,
    required this.content,
    required this.date,
    this.likesCount = 0,
    this.postImgUrl = '',
    this.commentCount = 0,
  });

  // Ajouter pour la sérialisation si nécessaire
  factory Post.fromJson(Map<String, dynamic> json) => _$PostFromJson(json);
  Map<String, dynamic> toJson() => _$PostToJson(this);
}

@JsonSerializable()
class Comment {
  String id;
  String replyingTo;
  String relatedPostId;
  String ownerId;
  String ownerName;
  String ownerImgUrl;
  String content;
  @TimestampConverter()
  DateTime date;
  @JsonKey(defaultValue: 0)
  int likesCount;
  @JsonKey(includeFromJson: false)
  int replyCount = 0;
  @JsonKey(includeFromJson: false)
  bool showReplies = false;
  @JsonKey(includeFromJson: false)
  List<Comment> replies = [];

  Comment({
    required this.id,
    required this.replyingTo,
    required this.relatedPostId,
    required this.ownerId,
    required this.ownerName,
    required this.ownerImgUrl,
    required this.content,
    required this.date,
    this.likesCount = 0,
  });

  factory Comment.fromJson(Map<String, dynamic> json) => _$CommentFromJson(json);
  Map<String, dynamic> toJson() => _$CommentToJson(this);
}

// Custom converter to handle Timestamp -> DateTime conversion
class TimestampConverter implements JsonConverter<DateTime, Timestamp> {
  const TimestampConverter();

  @override
  DateTime fromJson(Timestamp timestamp) => timestamp.toDate();

  @override
  Timestamp toJson(DateTime date) => Timestamp.fromDate(date);
}
