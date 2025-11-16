// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'food_transfer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Food _$FoodFromJson(Map<String, dynamic> json) => Food(
  addedBy: json['addedBy'] as String,
  dateAdded: const TimestampConverter().fromJson(
    json['dateAdded'] as Timestamp,
  ),
  description: json['description'] as String? ?? '',
  imgUrl: json['imgUrl'] as String,
  foodId: json['foodId'] as String,
  isPurchased: json['isPurchased'] as bool,
  name: json['name'] as String,
  quantity: (json['quantity'] as num).toInt(),
  householdId: json['householdId'] as String? ?? '',
);

Map<String, dynamic> _$FoodToJson(Food instance) => <String, dynamic>{
  'foodId': instance.foodId,
  'imgUrl': instance.imgUrl,
  'name': instance.name,
  'dateAdded': const TimestampConverter().toJson(instance.dateAdded),
  'householdId': instance.householdId,
  'addedBy': instance.addedBy,
  'description': instance.description,
  'isPurchased': instance.isPurchased,
  'quantity': instance.quantity,
};

SavedFood _$SavedFoodFromJson(Map<String, dynamic> json) => SavedFood(
  id: json['id'] as String,
  foodId: json['foodId'] as String,
  dateAdded: const TimestampConverter().fromJson(
    json['dateAdded'] as Timestamp,
  ),
  description: json['description'] as String? ?? '',
  imgUrl: json['imgUrl'] as String,
  name: json['name'] as String,
  addedToGrocery: json['addedToGrocery'] as bool? ?? false,
)..householdId = json['householdId'] as String? ?? '';

Map<String, dynamic> _$SavedFoodToJson(SavedFood instance) => <String, dynamic>{
  'foodId': instance.foodId,
  'imgUrl': instance.imgUrl,
  'name': instance.name,
  'dateAdded': const TimestampConverter().toJson(instance.dateAdded),
  'householdId': instance.householdId,
  'description': instance.description,
  'id': instance.id,
  'addedToGrocery': instance.addedToGrocery,
};
