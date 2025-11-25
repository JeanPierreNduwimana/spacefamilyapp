// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'posts_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Post _$PostFromJson(Map<String, dynamic> json) => Post(
  id: json['id'] as String,
  ownerId: json['ownerId'] as String,
  ownerName: json['ownerName'] as String,
  ownerImgUrl: json['ownerImgUrl'] as String,
  content: json['content'] as String,
  date: const TimestampConverter().fromJson(json['date'] as Timestamp),
  likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
  postImgUrl: json['postImgUrl'] as String? ?? '',
  commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$PostToJson(Post instance) => <String, dynamic>{
  'id': instance.id,
  'ownerId': instance.ownerId,
  'ownerName': instance.ownerName,
  'ownerImgUrl': instance.ownerImgUrl,
  'content': instance.content,
  'date': const TimestampConverter().toJson(instance.date),
  'likesCount': instance.likesCount,
  'postImgUrl': instance.postImgUrl,
  'commentCount': instance.commentCount,
};

Comment _$CommentFromJson(Map<String, dynamic> json) => Comment(
  id: json['id'] as String,
  replyingTo: json['replyingTo'] as String,
  relatedPostId: json['relatedPostId'] as String,
  ownerId: json['ownerId'] as String,
  ownerName: json['ownerName'] as String,
  ownerImgUrl: json['ownerImgUrl'] as String,
  content: json['content'] as String,
  date: const TimestampConverter().fromJson(json['date'] as Timestamp),
  likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$CommentToJson(Comment instance) => <String, dynamic>{
  'id': instance.id,
  'replyingTo': instance.replyingTo,
  'relatedPostId': instance.relatedPostId,
  'ownerId': instance.ownerId,
  'ownerName': instance.ownerName,
  'ownerImgUrl': instance.ownerImgUrl,
  'content': instance.content,
  'date': const TimestampConverter().toJson(instance.date),
  'likesCount': instance.likesCount,
};
