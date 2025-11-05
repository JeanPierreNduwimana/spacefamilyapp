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

LogInRequest _$LogInRequestFromJson(Map<String, dynamic> json) => LogInRequest(
      json['username'] as String,
      json['password'] as String,
    );

Map<String, dynamic> _$LogInRequestToJson(LogInRequest instance) =>
    <String, dynamic>{
      'username': instance.username,
      'password': instance.password,
    };

Member _$MemberFromJson(Map<String, dynamic> json) => Member(
      const TimestampConverter().fromJson(json['anniversary'] as Timestamp),
      (json['avgStars'] as num).toDouble(),
      json['lastHouseholdSelected'] as String,
      json['id'] as String,
      json['profileDescr'] as String,
      json['profileImgUrl'] as String,
      json['username'] as String,
    );

Map<String, dynamic> _$MemberToJson(Member instance) => <String, dynamic>{
      'anniversary': const TimestampConverter().toJson(instance.anniversary),
      'avgStars': instance.avgStars,
      'lastHouseholdSelected': instance.lastHouseholdSelected,
      'id': instance.id,
      'profileDescr': instance.profileDescr,
      'profileImgUrl': instance.profileImgUrl,
      'username': instance.username,
    };

Food _$FoodFromJson(Map<String, dynamic> json) => Food(
      addedBy: json['addedBy'] as String,
      dateAdded:
          const TimestampConverter().fromJson(json['dateAdded'] as Timestamp),
      description: json['description'] as String,
      imgUrl: json['imgUrl'] as String,
      id: json['id'] as String,
      isPurchased: json['isPurchased'] as bool,
      name: json['name'] as String,
      quantity: (json['quantity'] as num).toInt(),
    );

Map<String, dynamic> _$FoodToJson(Food instance) => <String, dynamic>{
      'id': instance.id,
      'imgUrl': instance.imgUrl,
      'name': instance.name,
      'dateAdded': const TimestampConverter().toJson(instance.dateAdded),
      'addedBy': instance.addedBy,
      'description': instance.description,
      'isPurchased': instance.isPurchased,
      'quantity': instance.quantity,
    };

SavedFood _$SavedFoodFromJson(Map<String, dynamic> json) => SavedFood(
      imgUrl: json['imgUrl'] as String,
      id: json['id'] as String,
      name: json['name'] as String,
      dateAdded:
          const TimestampConverter().fromJson(json['dateAdded'] as Timestamp),
      addedToGrocery: json['addedToGrocery'] as bool? ?? false,
    );

Map<String, dynamic> _$SavedFoodToJson(SavedFood instance) => <String, dynamic>{
      'id': instance.id,
      'imgUrl': instance.imgUrl,
      'name': instance.name,
      'dateAdded': const TimestampConverter().toJson(instance.dateAdded),
      'addedToGrocery': instance.addedToGrocery,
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
