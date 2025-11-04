import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/household_screens/no_household_screen.dart';
import 'package:espace_famille/screens/posts_screens/posts_screen.dart';
import 'package:espace_famille/screens/signin_screen.dart';
import 'package:espace_famille/utils/current_user_provider.dart';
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

  static Widget? verifyUserOnly(BuildContext context, User? user) {
    if (user == null) {
      goToSignInScreen(context);
      return const SizedBox.shrink();
    }

    return null;
  }

  static Widget? verifyUserAndHousehold(
      BuildContext context, User? user, String? householdId) {
    if (user == null) {
      goToSignInScreen(context);
      return const SizedBox.shrink();
    }
    if (householdId == null) {
      return NoHouseholdScreen(userId: user.uid);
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
    final errorWidget = ScreenManagerBase.verifyUserAndHousehold(
        context, provider.user, provider.householdId);

    return errorWidget ??
        widget.screenToBuild(
          ScreenContext(provider.user!, provider.householdId!, context),
        );
  }
}

/// [ScreenManager] is a class that behaves as a wrapper and provider to screens by providing the [BaseContext] *
class UserOnlyScreenManager extends ScreenManagerBase<BaseContext> {
  const UserOnlyScreenManager({super.key, required super.screenToBuild});
  @override
  State<UserOnlyScreenManager> createState() => _UserOnlyScreenManagerState();
}

class _UserOnlyScreenManagerState extends State<UserOnlyScreenManager> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CurrentUserProvider>();
    final errorWidget =
        ScreenManagerBase.verifyUserOnly(context, provider.user);
    return errorWidget ??
        widget.screenToBuild(BaseContext(provider.user!, context));
  }
}

/// This class is for sreens (ex: [PostsScreen]) that needs all households that a user is part of
/// in order to display information based on the [currentHouseholdId].
class ScreenManagerMultipleHouseholds
    extends ScreenManagerBase<ScreenContextMultipleHouseholds> {
  const ScreenManagerMultipleHouseholds(
      {super.key, required super.screenToBuild});
  @override
  State<ScreenManagerMultipleHouseholds> createState() =>
      _ScreenManagerMultipleHouseholdsState();
}

class _ScreenManagerMultipleHouseholdsState
    extends State<ScreenManagerMultipleHouseholds> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CurrentUserProvider>();
    final errorWidget = ScreenManagerBase.verifyUserAndHousehold(
        context, provider.user, provider.householdId);

    return errorWidget ??
        widget.screenToBuild(ScreenContextMultipleHouseholds(
            provider.user!, context, provider.getAllHouseHolds));
  }
}
