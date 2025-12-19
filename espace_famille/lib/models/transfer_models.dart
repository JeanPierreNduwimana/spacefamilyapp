import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
part 'transfer_models.g.dart';

/// dart run build_runner build --delete-conflicting-outputs

@JsonSerializable()
class SignUpRequest {
  SignUpRequest(this.username, this.birthday, this.password, this.confirmPassword);

  String username;
  String birthday;
  String password;
  String confirmPassword;

  factory SignUpRequest.fromJson(Map<String, dynamic> json) => _$SignUpRequestFromJson(json);
  Map<String, dynamic> toJson() => _$SignUpRequestToJson(this);
}

@JsonSerializable()
class LogInRequest {
  LogInRequest(this.username, this.password);

  String username;
  String password;

  factory LogInRequest.fromJson(Map<String, dynamic> json) => _$LogInRequestFromJson(json);
  Map<String, dynamic> toJson() => _$LogInRequestToJson(this);
}

@JsonSerializable()
class Member {
  String id;
  String username;
  @JsonKey(defaultValue: '')
  String displayName;
  @JsonKey(defaultValue: '')
  String profileDescr;
  @JsonKey(defaultValue: '')
  String profileImgUrl;
  @TimestampConverter()
  DateTime birthday;
  @JsonKey(includeFromJson: false)
  Household? lastHouseholdSelected;

  Member({
    required this.id,
    required this.username,
    this.displayName = '',
    this.profileDescr = '',
    this.profileImgUrl = '',
    required this.birthday,
    this.lastHouseholdSelected,
  });

  factory Member.fromJson(Map<String, dynamic> json) => _$MemberFromJson(json);
  Map<String, dynamic> toJson() => _$MemberToJson(this);
}

// Custom converter to handle Timestamp -> DateTime conversion
class TimestampConverter implements JsonConverter<DateTime, Timestamp> {
  const TimestampConverter();

  @override
  DateTime fromJson(Timestamp timestamp) => timestamp.toDate();

  @override
  Timestamp toJson(DateTime date) => Timestamp.fromDate(date);
}

@JsonSerializable()
class Household {
  String id;
  String name;
  String code;
  String imgUrl;
  Household(this.id, this.name, this.code, this.imgUrl);

  factory Household.fromJson(Map<String, dynamic> json) => _$HouseholdFromJson(json);
  Map<String, dynamic> toJson() => _$HouseholdToJson(this);
}

@JsonSerializable()
class HouseholdMembers {
  String householdId;
  String memberId;
  HouseholdMembers(this.memberId, this.householdId);

  factory HouseholdMembers.fromJson(Map<String, dynamic> json) => _$HouseholdMembersFromJson(json);
  Map<String, dynamic> toJson() => _$HouseholdMembersToJson(this);
}
