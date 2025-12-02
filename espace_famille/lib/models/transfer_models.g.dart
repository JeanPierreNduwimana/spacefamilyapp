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
  const TimestampConverter().fromJson(json['birthday'] as Timestamp),
  json['id'] as String,
  json['profileDescr'] as String,
  json['profileImgUrl'] as String,
  json['username'] as String,
);

Map<String, dynamic> _$MemberToJson(Member instance) => <String, dynamic>{
  'birthday': const TimestampConverter().toJson(instance.birthday),
  'id': instance.id,
  'profileDescr': instance.profileDescr,
  'profileImgUrl': instance.profileImgUrl,
  'username': instance.username,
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
