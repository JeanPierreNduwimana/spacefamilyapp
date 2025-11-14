import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/services/groceries_service.dart';
import 'package:flutter/material.dart';

class BaseContext {
  final Member member;
  final BuildContext context;
  final bool connectionCheck;

  BaseContext(
      {required this.member,
      required this.context,
      required this.connectionCheck});
}

class ScreenContext extends BaseContext {
  /// [household] : this property can have also user.uid as a householdId in cases
  /// Example: when we want to fetch user's grocery list.
  Household household;
  ScreenContext(
      {required super.member,
      required this.household,
      required super.context,
      required super.connectionCheck});

  static ScreenContext getFrom(ScreenContextMultipleHouseholds screen) {
    screen.currentHousehold ??= screen.households.first;

    return ScreenContext(
        member: screen.member,
        household: screen.currentHousehold!,
        context: screen.context,
        connectionCheck: screen.connectionCheck);
  }
}

class GroceryContext implements ScreenContext {
  final TypeOfGroceryList typeOfGroceryList;

  GroceryContext(
    ScreenContext screenContext,
    this.typeOfGroceryList,
  )   : household = screenContext.household,
        context = screenContext.context,
        member = screenContext.member,
        connectionCheck = screenContext.connectionCheck;

  @override
  Household household;

  @override
  BuildContext context;

  @override
  Member member;

  @override
  bool connectionCheck;
}

class ScreenContextMultipleHouseholds extends BaseContext {
  final List<Household> households;
  Household? currentHousehold;

  ScreenContextMultipleHouseholds(
      {required super.member,
      required super.context,
      required super.connectionCheck,
      required this.households,
      this.currentHousehold});
}
