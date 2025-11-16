// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transfer_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SignUpRequest _$SignUpRequestFromJson(Map<String, dynamic> json) =>
    SignUpRequest(
      json['username'] as String,
      json['birthday'] as String,
      json['password'] as String,
      json['confirmPassword'] as String,
    );

Map<String, dynamic> _$SignUpRequestToJson(SignUpRequest instance) =>
    <String, dynamic>{
      'username': instance.username,
      'birthday': instance.birthday,
      'password': instance.password,
      'confirmPassword': instance.confirmPassword,
    };

LogInRequest _$LogInRequestFromJson(Map<String, dynamic> json) =>
    LogInRequest(json['username'] as String, json['password'] as String);

Map<String, dynamic> _$LogInRequestToJson(LogInRequest instance) =>
    <String, dynamic>{
      'username': instance.username,
      'password': instance.password,
    };

Member _$MemberFromJson(Map<String, dynamic> json) => Member(
  birthday: const TimestampConverter().fromJson(json['birthday'] as Timestamp),
  id: json['id'] as String,
  username: json['username'] as String,
  profileDescr: json['profileDescr'] as String? ?? '',
  profileImgUrl: json['profileImgUrl'] as String? ?? '',
);

Map<String, dynamic> _$MemberToJson(Member instance) => <String, dynamic>{
  'birthday': const TimestampConverter().toJson(instance.birthday),
  'id': instance.id,
  'profileDescr': instance.profileDescr,
  'profileImgUrl': instance.profileImgUrl,
  'username': instance.username,
};

Post _$PostFromJson(Map<String, dynamic> json) => Post(
  json['id'] as String,
  json['owner'] as String,
  json['content'] as String,
  const TimestampConverter().fromJson(json['date'] as Timestamp),
  (json['likesCount'] as num).toInt(),
  json['imgUrl'] as String? ?? '',
  (json['commentCount'] as num).toInt(),
);

Map<String, dynamic> _$PostToJson(Post instance) => <String, dynamic>{
  'id': instance.id,
  'owner': instance.owner,
  'content': instance.content,
  'date': const TimestampConverter().toJson(instance.date),
  'likesCount': instance.likesCount,
  'imgUrl': instance.imgUrl,
  'commentCount': instance.commentCount,
};

Comment _$CommentFromJson(Map<String, dynamic> json) => Comment(
  json['id'] as String,
  json['replyingTo'] as String,
  json['owner'] as String,
  json['content'] as String,
  const TimestampConverter().fromJson(json['date'] as Timestamp),
  (json['likesCount'] as num).toInt(),
);

Map<String, dynamic> _$CommentToJson(Comment instance) => <String, dynamic>{
  'id': instance.id,
  'replyingTo': instance.replyingTo,
  'owner': instance.owner,
  'content': instance.content,
  'date': const TimestampConverter().toJson(instance.date),
  'likesCount': instance.likesCount,
};

Household _$HouseholdFromJson(Map<String, dynamic> json) => Household(
  json['id'] as String,
  json['name'] as String,
  json['code'] as String,
  json['imgUrl'] as String,
);

Map<String, dynamic> _$HouseholdToJson(Household instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'code': instance.code,
  'imgUrl': instance.imgUrl,
};
