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
  id: json['id'] as String,
  username: json['username'] as String,
  displayName: json['displayName'] as String? ?? '',
  profileDescr: json['profileDescr'] as String? ?? '',
  profileImgUrl: json['profileImgUrl'] as String? ?? '',
  birthday: const TimestampConverter().fromJson(json['birthday'] as Timestamp),
);

Map<String, dynamic> _$MemberToJson(Member instance) => <String, dynamic>{
  'id': instance.id,
  'username': instance.username,
  'displayName': instance.displayName,
  'profileDescr': instance.profileDescr,
  'profileImgUrl': instance.profileImgUrl,
  'birthday': const TimestampConverter().toJson(instance.birthday),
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

HouseholdMembers _$HouseholdMembersFromJson(Map<String, dynamic> json) =>
    HouseholdMembers(json['memberId'] as String, json['householdId'] as String);

Map<String, dynamic> _$HouseholdMembersToJson(HouseholdMembers instance) =>
    <String, dynamic>{
      'householdId': instance.householdId,
      'memberId': instance.memberId,
    };
