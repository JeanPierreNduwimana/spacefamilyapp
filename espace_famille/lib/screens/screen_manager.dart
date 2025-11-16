import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/grocery_screens/grocery_list_screen.dart';
import 'package:espace_famille/screens/household_screens/no_household_screen.dart';
import 'package:espace_famille/screens/signin_screen.dart';
import 'package:espace_famille/services/groceries_service.dart';
import 'package:espace_famille/utils/current_user_provider.dart';
import 'package:espace_famille/models/context_models.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

typedef ScreenBuilder<TCtx> = Widget Function(TCtx);

/// [ScreenManagerBase] is a base class that screenmanagers will inherit *
abstract class ScreenManagerBase<TCtx> extends StatefulWidget {
  final ScreenBuilder<TCtx> screenToBuild;
  const ScreenManagerBase({super.key, required this.screenToBuild});

  static void goToSignInScreen(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const SignInScreen()),
        (route) => false,
      );
    });
  }

  static Widget? verifyUser(BuildContext context, Member? member) {
    if (member == null) {
      goToSignInScreen(context);
      return const SizedBox.shrink();
    }

    return null;
  }

  static Widget? verifyHousehold(
    BuildContext context,
    List<Household> householdId,
  ) {
    if (householdId.isEmpty) {
      return NoHouseholdScreen();
    }

    return null;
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
    final memberErrorScreen = ScreenManagerBase.verifyUser(
      context,
      provider.member,
    );
    final houseHoldErrorScreen = ScreenManagerBase.verifyHousehold(
      context,
      provider.getAllHouseHolds,
    );

    return memberErrorScreen ??
        houseHoldErrorScreen ??
        widget.screenToBuild(
          ScreenContext(
            member: provider.member!,
            households: provider.getAllHouseHolds,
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
    final memberErrorScreen = ScreenManagerBase.verifyUser(
      context,
      provider.member,
    );
    return memberErrorScreen ??
        widget.screenToBuild(
          BaseContext(
            member: provider.member!,
            context: context,
            connectionCheck: provider.connectionCheck,
          ),
        );
  }
}

class GroceryScreenManager
    extends ScreenManagerBase<ScreenContextMultipleHouseholds> {
  const GroceryScreenManager({super.key, required super.screenToBuild});
  @override
  State<GroceryScreenManager> createState() =>
      _ScreenManagerMultipleHouseholdsState();
}

class _ScreenManagerMultipleHouseholdsState
    extends State<GroceryScreenManager> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CurrentUserProvider>();

    final memberErrorScreen = ScreenManagerBase.verifyUser(
      context,
      provider.member,
    );
    final houseHoldErrorScreen = ScreenManagerBase.verifyHousehold(
      context,
      provider.getAllHouseHolds,
    );

    if (memberErrorScreen != null) {
      return memberErrorScreen;
    }

    if (houseHoldErrorScreen != null) {
      // Returning only member's grocery list
      final groceryListByType = GroceryListByType(
        householdOrUserId: provider.member!.id,
        groceryTitleName: "My Grocery",
        shortFoodListOf3: [],
        groceryToStream: GroceriesService().streamUserFoods(
          provider.member!.id,
        ),
        typeOfGroceryList: TypeOfGroceryList.userGrocery,
        relatedImgUrl: '',
      );

      return GroceryListScreen(
        groceryListModel: GroceryListModel(
          groceryList: [groceryListByType],
          currentGroceryList: groceryListByType,
        ),
      );
    }

    // Returning all grocery lists by type from all member's households
    // including member's grocery list
    return widget.screenToBuild(
      ScreenContextMultipleHouseholds(
        member: provider.member!,
        context: context,
        connectionCheck: provider.connectionCheck,
        households: provider.getAllHouseHolds,
      ),
    );
  }
}

class PostsScreenManager
    extends ScreenManagerBase<ScreenContextMultipleHouseholds> {
  const PostsScreenManager({super.key, required super.screenToBuild});
  @override
  State<PostsScreenManager> createState() => _PostsScreenManagerState();
}

class _PostsScreenManagerState extends State<PostsScreenManager> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CurrentUserProvider>();

    final memberErrorScreen = ScreenManagerBase.verifyUser(
      context,
      provider.member,
    );
    final houseHoldErrorScreen = ScreenManagerBase.verifyHousehold(
      context,
      provider.getAllHouseHolds,
    );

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
