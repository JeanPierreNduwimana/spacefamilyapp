import 'package:espace_famille/models/context_models.dart';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/models/food_models.dart';
import 'package:espace_famille/screens/food_screens/food_list_screens/food_list_screen.dart';
import 'package:espace_famille/screens/household_screens/no_household_screen.dart';
import 'package:espace_famille/screens/signin_screen.dart';
import 'package:espace_famille/services/food_service.dart';
import 'package:espace_famille/utils/current_user_provider.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

typedef ScreenBuilder<TCtx> = Widget Function(TCtx);

/// [ScreenManagerBase] is a base class that screenmanagers will inherit *
abstract class ScreenManagerBase<TCtx> extends StatefulWidget {
  final ScreenBuilder<TCtx> screenToBuild;
  const ScreenManagerBase({super.key, required this.screenToBuild});

  static void goToSignInScreen(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(
        context,
        rootNavigator: true,
      ).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const SignInScreen()), (route) => false);
    });
  }

  static Widget? verifyUser(BuildContext context, Member? member) {
    if (member == null) {
      goToSignInScreen(context);
      return const SizedBox.shrink();
    }

    return null;
  }

  static Widget? verifyHousehold(BuildContext context, Household? householdId) {
    if (householdId == null) {
      return NoHouseholdScreen();
    }

    return null;
  }

  static Widget waitingWidget() {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            Text('En attente...'),
            WidgetService().loadingCircle(size: 20, color: Colors.red),
          ],
        ),
      ),
    );
  }
}

/// [ScreenManager] is a class that behaves as a wrapper and provider to screens by providing the [ScreenContext] *
class ScreenManager extends ScreenManagerBase<ScreenContext> {
  const ScreenManager({super.key, required super.screenToBuild});
  @override
  State<ScreenManager> createState() => _ScreenManagerState();
}

class _ScreenManagerState extends State<ScreenManager> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CurrentUserProvider>();
    if (provider.initialWaiting) {
      return ScreenManagerBase.waitingWidget();
    }
    final memberErrorScreen = ScreenManagerBase.verifyUser(context, provider.member);
    final houseHoldErrorScreen = ScreenManagerBase.verifyHousehold(context, provider.household);

    return memberErrorScreen ??
        houseHoldErrorScreen ??
        widget.screenToBuild(
          ScreenContext(
            member: provider.member!,
            household: provider.household!,
            context: context,
            connectionCheck: provider.connectionCheck,
          ),
        );
  }
}

class UserOnlyScreenManager extends ScreenManagerBase<BaseContext> {
  /// [UserOnlyScreenManager] is a class that behaves as a wrapper and provider to screens by providing the [BaseContext]
  /// to the screens that don't need to use the [Household] class.
  const UserOnlyScreenManager({super.key, required super.screenToBuild});
  @override
  State<UserOnlyScreenManager> createState() => _UserOnlyScreenManagerState();
}

class _UserOnlyScreenManagerState extends State<UserOnlyScreenManager> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CurrentUserProvider>();
    if (provider.initialWaiting) {
      return ScreenManagerBase.waitingWidget();
    }
    final memberErrorScreen = ScreenManagerBase.verifyUser(context, provider.member);
    return memberErrorScreen ??
        widget.screenToBuild(
          BaseContext(member: provider.member!, context: context, connectionCheck: provider.connectionCheck),
        );
  }
}

class FoodListScreenManager extends ScreenManagerBase<ScreenContextMultipleHouseholds> {
  const FoodListScreenManager({super.key, required super.screenToBuild});
  @override
  State<FoodListScreenManager> createState() => _ScreenManagerMultipleHouseholdsState();
}

class _ScreenManagerMultipleHouseholdsState extends State<FoodListScreenManager> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CurrentUserProvider>();
    if (provider.initialWaiting) {
      return ScreenManagerBase.waitingWidget();
    }
    final memberErrorScreen = ScreenManagerBase.verifyUser(context, provider.member);
    final houseHoldErrorScreen = ScreenManagerBase.verifyHousehold(context, provider.household);

    if (memberErrorScreen != null) {
      return memberErrorScreen;
    }

    if (houseHoldErrorScreen != null) {
      // Returning only member's food list
      final foodListByType = FoodListByType(
        householdOrUserId: provider.member!.id,
        foodListTitleName: "My Grocery",
        isUserFoodList: true,
        foodList: [],
        foodListToStream: FoodService().streamMemberFoods(provider.member!.id),
        typeOfFoodList: TypeOfFoodList.memberFoods,
        relatedImgUrl: '',
      );

      return FoodListScreen(foodListByType: [foodListByType], currentFoodList: foodListByType);
    }

    // Returning all food lists by type from all member's households
    // including member's grocery list
    return widget.screenToBuild(
      ScreenContextMultipleHouseholds(
        member: provider.member!,
        context: context,
        connectionCheck: provider.connectionCheck,
        households: provider.getAllHouseHoldsUserIncluded,
      ),
    );
  }
}

class PostsScreenManager extends ScreenManagerBase<ScreenContextMultipleHouseholds> {
  const PostsScreenManager({super.key, required super.screenToBuild});
  @override
  State<PostsScreenManager> createState() => _PostsScreenManagerState();
}

class _PostsScreenManagerState extends State<PostsScreenManager> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CurrentUserProvider>();
    if (provider.initialWaiting) {
      return ScreenManagerBase.waitingWidget();
    }
    final memberErrorScreen = ScreenManagerBase.verifyUser(context, provider.member);
    final houseHoldErrorScreen = ScreenManagerBase.verifyHousehold(context, provider.household);

    return memberErrorScreen ??
        houseHoldErrorScreen ??
        widget.screenToBuild(
          ScreenContextMultipleHouseholds(
            member: provider.member!,
            context: context,
            connectionCheck: provider.connectionCheck,
            households: provider.getAllHouseHolds,
            currentHousehold: provider.member!.lastHouseholdSelected,
          ),
        );
  }
}
