import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:espace_famille/services/food_service.dart';
import 'package:json_annotation/json_annotation.dart';
part 'food_models.g.dart';

abstract class FoodModel {
  String id;
  @JsonKey(defaultValue: '')
  String imgUrl;
  String name;
  @TimestampConverter()
  DateTime dateAdded;

  FoodModel({required this.id, this.imgUrl = '', required this.name, required this.dateAdded});
}

@JsonSerializable()
class Food extends FoodModel {
  String ownerId;
  String ownerUserName;
  @JsonKey(defaultValue: '')
  String ownerImgUrl;
  @JsonKey(defaultValue: '')
  String description;
  bool isPurchased;
  int quantity;

  Food({
    required this.ownerId,
    required this.ownerUserName,
    this.ownerImgUrl = '',
    required super.dateAdded,
    this.description = '',
    super.imgUrl,
    required super.id,
    required this.isPurchased,
    required super.name,
    required this.quantity,
  });

  // Use JsonSerializable for automatic JSON serialization
  factory Food.fromJson(Map<String, dynamic> json) => _$FoodFromJson(json);
  Map<String, dynamic> toJson() => _$FoodToJson(this);
}

@JsonSerializable()
class SavedFood extends FoodModel {
  @JsonKey(includeFromJson: false)
  int quantity = 0;

  @JsonKey(defaultValue: false)
  bool addedToFoodList;

  SavedFood({
    required super.imgUrl,
    required super.id,
    required super.name,
    required super.dateAdded,
    required this.addedToFoodList,
  });
  factory SavedFood.fromJson(Map<String, dynamic> json) => _$SavedFoodFromJson(json);
  Map<String, dynamic> toJson() => _$SavedFoodToJson(this);
}

class FoodListByType {
  final String householdOrUserId;
  final String foodListTitleName;
  final String relatedImgUrl;
  final List<Food> foodList;
  final bool isUserFoodList;
  final Stream<List<Food>> foodListToStream;
  final TypeOfFoodList typeOfFoodList;
  FoodListByType({
    required this.householdOrUserId,
    required this.foodListTitleName,
    required this.relatedImgUrl,
    required this.foodList,
    this.isUserFoodList = false,
    required this.foodListToStream,
    required this.typeOfFoodList,
  });
}

class TimestampConverter implements JsonConverter<DateTime, Timestamp> {
  const TimestampConverter();

  @override
  DateTime fromJson(Timestamp timestamp) => timestamp.toDate();

  @override
  Timestamp toJson(DateTime date) => Timestamp.fromDate(date);
}
