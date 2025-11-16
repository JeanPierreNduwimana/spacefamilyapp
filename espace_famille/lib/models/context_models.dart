import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/services/groceries_service.dart';
import 'package:flutter/material.dart';

class BaseContext {
  final Member member;
  final BuildContext context;
  final bool connectionCheck;

  BaseContext({
    required this.member,
    required this.context,
    required this.connectionCheck,
  });
}

class ScreenContext extends BaseContext {
  /// [households] : this property can have also user.uid as a householdId in cases
  /// Example: when we want to fetch user's grocery list.
  List<Household> households;
  ScreenContext({
    required super.member,
    required this.households,
    required super.context,
    required super.connectionCheck,
  });

  static ScreenContext getFrom(ScreenContextMultipleHouseholds screen) {
    return ScreenContext(
      member: screen.member,
      households: screen.households,
      context: screen.context,
      connectionCheck: screen.connectionCheck,
    );
  }
}

class GroceryContextMultipleHouseholds implements ScreenContext {
  final TypeOfGroceryList typeOfGroceryList;

  GroceryContextMultipleHouseholds(
    ScreenContext screenContext,
    this.typeOfGroceryList,
  ) : households = screenContext.households,
      context = screenContext.context,
      member = screenContext.member,
      connectionCheck = screenContext.connectionCheck;

  @override
  BuildContext context;

  @override
  Member member;

  @override
  bool connectionCheck;

  @override
  List<Household> households;
}

class GroceryContextSingleHouseholds {
  final BuildContext context;
  final Member member;
  final bool connectionCheck;
  Household? household;

  GroceryContextSingleHouseholds({
    required this.context,
    required this.member,
    required this.connectionCheck,
    this.household,
  });

  static GroceryContextSingleHouseholds getFrom({
    required GroceryContextMultipleHouseholds gc,
    Household? household,
  }) {
    return GroceryContextSingleHouseholds(
      context: gc.context,
      member: gc.member,
      connectionCheck: gc.connectionCheck,
      household: household,
    );
  }
}

class ScreenContextMultipleHouseholds extends BaseContext {
  final List<Household> households;
  Household? currentHousehold;

  ScreenContextMultipleHouseholds({
    required super.member,
    required super.context,
    required super.connectionCheck,
    required this.households,
    this.currentHousehold,
  });
}
