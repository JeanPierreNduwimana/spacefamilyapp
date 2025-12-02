// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'food_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Food _$FoodFromJson(Map<String, dynamic> json) => Food(
  ownerId: json['ownerId'] as String,
  ownerUserName: json['ownerUserName'] as String,
  ownerImgUrl: json['ownerImgUrl'] as String? ?? '',
  dateAdded: const TimestampConverter().fromJson(
    json['dateAdded'] as Timestamp,
  ),
  description: json['description'] as String? ?? '',
  imgUrl: json['imgUrl'] as String? ?? '',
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
  'ownerId': instance.ownerId,
  'ownerUserName': instance.ownerUserName,
  'ownerImgUrl': instance.ownerImgUrl,
  'description': instance.description,
  'isPurchased': instance.isPurchased,
  'quantity': instance.quantity,
};

SavedFood _$SavedFoodFromJson(Map<String, dynamic> json) => SavedFood(
  imgUrl: json['imgUrl'] as String? ?? '',
  id: json['id'] as String,
  name: json['name'] as String,
  dateAdded: const TimestampConverter().fromJson(
    json['dateAdded'] as Timestamp,
  ),
  addedToFoodList: json['addedToFoodList'] as bool? ?? false,
);

Map<String, dynamic> _$SavedFoodToJson(SavedFood instance) => <String, dynamic>{
  'id': instance.id,
  'imgUrl': instance.imgUrl,
  'name': instance.name,
  'dateAdded': const TimestampConverter().toJson(instance.dateAdded),
  'addedToFoodList': instance.addedToFoodList,
};
