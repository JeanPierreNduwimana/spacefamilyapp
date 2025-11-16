import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';
part 'food_transfer.g.dart';

abstract class FoodModel {
  String foodId;
  String imgUrl;
  String name;
  @TimestampConverter()
  DateTime dateAdded;
  @JsonKey(defaultValue: '')
  String householdId;

  FoodModel({
    required this.foodId,
    required this.imgUrl,
    required this.name,
    required this.dateAdded,
    this.householdId = '',
  });
}

@JsonSerializable()
class Food extends FoodModel {
  String addedBy;
  @JsonKey(defaultValue: '')
  String description;
  bool isPurchased;
  int quantity;

  Food({
    required this.addedBy,
    required super.dateAdded,
    this.description = '',
    required super.imgUrl,
    required super.foodId,
    required this.isPurchased,
    required super.name,
    required this.quantity,
    super.householdId,
  });

  static Food fromSavedFood({
    required SavedFood savedFood,
    required String addedBy,
    String houseHoldId = '',
  }) {
    return Food(
      addedBy: addedBy,
      dateAdded: DateTime.now(),
      imgUrl: savedFood.imgUrl,
      foodId: savedFood.foodId,
      isPurchased: false,
      name: savedFood.name,
      quantity: savedFood.quantity,
      householdId: houseHoldId,
    );
  }

  // Use JsonSerializable for automatic JSON serialization
  factory Food.fromJson(Map<String, dynamic> json) => _$FoodFromJson(json);
  Map<String, dynamic> toJson() => _$FoodToJson(this);
}
/*
@JsonSerializable()
class SavedFood extends FoodModel {
  @JsonKey(includeFromJson: false)
  int quantity = 0;

  @JsonKey(defaultValue: false)
  bool addedToGrocery;

  SavedFood({
    required super.imgUrl,
    required super.id,
    required super.name,
    required super.dateAdded,
    required this.addedToGrocery,
  });
  factory SavedFood.fromJson(Map<String, dynamic> json) =>
      _$SavedFoodFromJson(json);
  Map<String, dynamic> toJson() => _$SavedFoodToJson(this);
} */

@JsonSerializable()
class SavedFood extends Food {
  String id;
  @JsonKey(defaultValue: false)
  bool addedToGrocery;
  SavedFood({
    required this.id,
    required super.name,
    required super.foodId,
    required super.dateAdded,
    super.addedBy = '',
    super.description = '',
    required super.imgUrl,
    super.isPurchased = false,
    required this.addedToGrocery,
    super.quantity = 0,
  });

  static SavedFood fromFood({
    required Food food,
    required String newSavedFoodId,
    bool addedToGrocery = false,
  }) {
    return SavedFood(
      id: newSavedFoodId,
      foodId: food.foodId,
      addedBy: '',
      dateAdded: DateTime.now(),
      imgUrl: food.imgUrl,
      name: food.name,
      addedToGrocery: addedToGrocery,
    );
  }

  @override
  @JsonKey(includeFromJson: false)
  @protected // will be invisible to other classe because it is not needed on savedFood
  bool get isPurchased;

  @override
  @JsonKey(includeFromJson: false)
  @protected // will be invisible to other classe because it is not needed on savedFood
  String get addedBy;

  @JsonKey(includeFromJson: false)
  @override
  int get quantity => 0;

  factory SavedFood.fromJson(Map<String, dynamic> json) =>
      _$SavedFoodFromJson(json);
  @override
  Map<String, dynamic> toJson() => _$SavedFoodToJson(this);
}
