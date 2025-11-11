import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:espace_famille/services/groceries_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:json_annotation/json_annotation.dart';
part 'transfer_models.g.dart';

/// dart run build_runner build --delete-conflicting-outputs
///
@JsonSerializable()
class SignUpRequest {
  SignUpRequest(
      this.username, this.birthday, this.password, this.confirmPassword);

  String username;
  String birthday;
  String password;
  String confirmPassword;

  factory SignUpRequest.fromJson(Map<String, dynamic> json) =>
      _$SignUpRequestFromJson(json);
  Map<String, dynamic> toJson() => _$SignUpRequestToJson(this);
}

@JsonSerializable()
class LogInRequest {
  LogInRequest(this.username, this.password);

  String username;
  String password;

  factory LogInRequest.fromJson(Map<String, dynamic> json) =>
      _$LogInRequestFromJson(json);
  Map<String, dynamic> toJson() => _$LogInRequestToJson(this);
}

@JsonSerializable()
class Member {
  Member(this.anniversary, this.avgStars, this.lastHouseholdSelected, this.id,
      this.profileDescr, this.profileImgUrl, this.username);

  @TimestampConverter()
  DateTime anniversary;
  double avgStars;
  String lastHouseholdSelected;
  String id;
  String profileDescr;
  String profileImgUrl;
  String username;

  factory Member.fromJson(Map<String, dynamic> json) => _$MemberFromJson(json);
  Map<String, dynamic> toJson() => _$MemberToJson(this);
}

abstract class FoodModel {
  String id;
  String imgUrl;
  String name;
  @TimestampConverter()
  DateTime dateAdded;

  FoodModel({
    required this.id,
    required this.imgUrl,
    required this.name,
    required this.dateAdded,
  });
}

@JsonSerializable()
class Food extends FoodModel {
  String addedBy;
  String description;
  bool isPurchased;
  int quantity;

  Food({
    required this.addedBy,
    required super.dateAdded,
    required this.description,
    required super.imgUrl,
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
}

// Custom converter to handle Timestamp -> DateTime conversion
class TimestampConverter implements JsonConverter<DateTime, Timestamp> {
  const TimestampConverter();

  @override
  DateTime fromJson(Timestamp timestamp) => timestamp.toDate();

  @override
  Timestamp toJson(DateTime date) => Timestamp.fromDate(date);
}

class BaseContext {
  final User user;
  final BuildContext context;
  final bool connectionCheck;

  BaseContext(this.user, this.context, this.connectionCheck);
}

class ScreenContext extends BaseContext {
  /// [householdId] : this property can have also user.uid as a householdId in cases
  /// when we want to fetch user's grocery list.
  String householdId;
  ScreenContext(
      super.user, this.householdId, super.context, super.connectionCheck);
}

class GroceryContext implements ScreenContext {
  final TypeOfGroceryList typeOfGroceryList;

  GroceryContext(
    ScreenContext screenContext,
    this.typeOfGroceryList,
  )   : householdId = screenContext.householdId,
        context = screenContext.context,
        user = screenContext.user,
        connectionCheck = screenContext.connectionCheck;

  @override
  String householdId;

  @override
  BuildContext context;

  @override
  User user;

  @override
  bool connectionCheck;
}

class ScreenContextMultipleHouseholds extends BaseContext {
  final List<Household> households;

  ScreenContextMultipleHouseholds(
      super.user, super.context, super.connectionCheck, this.households);
}

///MOVED MODELS
///
@JsonSerializable()
class Post {
  String id;
  String owner;
  String content;
  @TimestampConverter()
  DateTime date;
  int likesCount;
  @JsonKey(defaultValue: '')
  String imgUrl;
  int commentCount;

  Post(this.id, this.owner, this.content, this.date, this.likesCount,
      this.imgUrl, this.commentCount);

  // Ajouter pour la sérialisation si nécessaire
  factory Post.fromJson(Map<String, dynamic> json) => _$PostFromJson(json);
  Map<String, dynamic> toJson() => _$PostToJson(this);
}

@JsonSerializable()
class Comment {
  String id;
  String replyingTo;
  String owner;
  String content;
  @TimestampConverter()
  DateTime date;
  int likesCount;
  @JsonKey(includeFromJson: false)
  int replyCount = 0;
  @JsonKey(includeFromJson: false)
  bool showReplies = false;
  @JsonKey(includeFromJson: false)
  List<Comment> replies = [];

  Comment(this.id, this.replyingTo, this.owner, this.content, this.date,
      this.likesCount);

  factory Comment.fromJson(Map<String, dynamic> json) =>
      _$CommentFromJson(json);
  Map<String, dynamic> toJson() => _$CommentToJson(this);
}

@JsonSerializable()
class Household {
  String id;
  String name;
  String code;
  String imgUrl;
  Household(this.id, this.name, this.code, this.imgUrl);

  factory Household.fromJson(Map<String, dynamic> json) =>
      _$HouseholdFromJson(json);
  Map<String, dynamic> toJson() => _$HouseholdToJson(this);
}

class GroceryListByType {
  final String householdOrUserId;
  final String groceryTitleName;
  final String relatedImgUrl;
  final List<Food> groceryList;
  final bool isUserGrocery;
  final Stream<List<Food>> groceryToStream;
  final TypeOfGroceryList typeOfGroceryList;
  GroceryListByType(
      {required this.householdOrUserId,
      required this.groceryTitleName,
      required this.relatedImgUrl,
      required this.groceryList,
      this.isUserGrocery = false,
      required this.groceryToStream,
      required this.typeOfGroceryList});
}

class Profile {
  String nom;
  String date;
  double nbEtoiles = 0;

  Profile(this.nom, this.date, this.nbEtoiles);
}

class TacheTemp {
  String descr = '';
  String img = '';
  List<String> sous_taches = [];

  TacheTemp(String _descr, String _img, bool _sous_taches) {
    descr = _descr;
    img = _img;
    if (_sous_taches) {
      sous_taches = ['sous taches 1', 'sous taches 2', 'sous taches 3'];
    }
  }
}
