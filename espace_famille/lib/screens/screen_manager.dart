import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/grocery_screens/grocery_list_screen.dart';
import 'package:espace_famille/screens/household_screens/no_household_screen.dart';
import 'package:espace_famille/screens/signin_screen.dart';
import 'package:espace_famille/services/groceries_service.dart';
import 'package:espace_famille/utils/current_user_provider.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:firebase_auth/firebase_auth.dart';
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

  static Widget? verifyUser(BuildContext context, User? user) {
    if (user == null) {
      goToSignInScreen(context);
      return const SizedBox.shrink();
    }

    return null;
  }

  static Widget? verifyHousehold(BuildContext context, String? householdId) {
    if (householdId == null) {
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
    final errorUser = ScreenManagerBase.verifyUser(context, provider.user);
    final errorHouseHold =
        ScreenManagerBase.verifyHousehold(context, provider.householdId);

    return errorUser ??
        errorHouseHold ??
        widget.screenToBuild(
          ScreenContext(provider.user!, provider.householdId!, context,
              provider.connectionCheck),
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
    final errorUser = ScreenManagerBase.verifyUser(context, provider.user);
    return errorUser ??
        widget.screenToBuild(
            BaseContext(provider.user!, context, provider.connectionCheck));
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

    final erroruser = ScreenManagerBase.verifyUser(context, provider.user);
    final errorHouseHold =
        ScreenManagerBase.verifyHousehold(context, provider.householdId);

    if (erroruser != null) {
      return erroruser;
    }

    if (errorHouseHold != null) {
      final groceryListByType = GroceryListByType(
          householdOrUserId: provider.user!.uid,
          groceryTitleName: "My Grocery",
          isUserGrocery: true,
          groceryList: [],
          groceryToStream:
              GroceriesService().streamUserGrocery(provider.user!.uid),
          typeOfGroceryList: TypeOfGroceryList.userGrocery,
          relatedImgUrl: '');

      return GroceryListScreen(
        groceryListByType: [groceryListByType],
        currentGroceryList: groceryListByType,
      );
    }

    return widget.screenToBuild(ScreenContextMultipleHouseholds(
        provider.user!,
        context,
        provider.connectionCheck,
        provider.getAllHouseHoldsUserIncluded));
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

    final erroruser = ScreenManagerBase.verifyUser(context, provider.user);
    final errorHouseHold =
        ScreenManagerBase.verifyHousehold(context, provider.householdId);

    return erroruser ??
        errorHouseHold ??
        widget.screenToBuild(ScreenContextMultipleHouseholds(provider.user!,
            context, provider.connectionCheck, provider.getAllHouseHolds));
  }
}
