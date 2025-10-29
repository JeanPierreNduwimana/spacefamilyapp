import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/screens/household_screens/no_household_screen.dart';
import 'package:espace_famille/screens/posts_screens/posts_screen.dart';
import 'package:espace_famille/screens/signin_screen.dart';
import 'package:espace_famille/utils/current_user_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ScreenManager extends StatefulWidget {
  final Widget Function(User user, String householdId) screenToBuild;
  const ScreenManager({super.key, required this.screenToBuild});

  @override
  State<ScreenManager> createState() => _ScreenManagerState();
}

class _ScreenManagerState extends State<ScreenManager> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CurrentUserProvider>();

    if (provider.user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const SignInScreen()),
          (route) => false,
        );
      });
      return const SizedBox.shrink();
    }
    if (provider.householdId == null) {
      return NoHouseholdScreen(userId: provider.user!.uid);
    }
    return widget.screenToBuild(provider.user!, provider.householdId!);
  }
}

/// This class is for sreens (ex: [PostsScreen]) that needs all households of a user
/// in order to display information based on the [currentHouseholdId].
class ScreenManagerFlex extends StatefulWidget {
  final Widget Function(
          User user, String? currentHouseholdId, List<Household> householdIds)
      screenToBuild;
  const ScreenManagerFlex({super.key, required this.screenToBuild});

  @override
  State<ScreenManagerFlex> createState() => _ScreenManagerFlexState();
}

class _ScreenManagerFlexState extends State<ScreenManagerFlex> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CurrentUserProvider>();

    if (provider.user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const SignInScreen()),
          (route) => false,
        );
      });
      return const SizedBox.shrink();
    }

    return widget.screenToBuild(
        provider.user!, provider.householdId, provider.getAllHouseHolds);
  }
}
