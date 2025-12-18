import 'package:espace_famille/screens/food_screens/food_list_by_type_screen.dart';
import 'package:espace_famille/screens/home_page_screen.dart';
import 'package:espace_famille/screens/member_screens/member_profile_screen.dart';
import 'package:espace_famille/screens/posts_screens/posts_screen.dart';
import 'package:espace_famille/utils/current_user_provider.dart';
import 'package:espace_famille/widgets/widget_service.dart';
import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';
import 'package:provider/provider.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final _accentColor = Colors.red;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CurrentUserProvider>();

    if (provider.initialWaiting) {
      return Scaffold(
        body: Center(child: WidgetService().loadingCircle(color: _accentColor, size: 24)),
      );
    }

    List<PersistentTabConfig> tabs() => [
      PersistentTabConfig(
        screen: const HomePageScreen(),
        item: ItemConfig(
          icon: const Icon(Icons.dashboard),
          title: "Home",
          inactiveIcon: Icon(Icons.dashboard_outlined),
          activeForegroundColor: _accentColor,
        ),
      ),
      PersistentTabConfig(
        screen: const FoodListByTypeScreen(),
        item: ItemConfig(
          icon: const Icon(Icons.local_grocery_store),
          title: "Grocery",
          inactiveIcon: Icon(Icons.local_grocery_store_outlined),
          activeForegroundColor: _accentColor,
        ),
      ),
      PersistentTabConfig(
        screen: const PostsScreen(),
        item: ItemConfig(
          icon: const Icon(Icons.diversity_2),
          title: "Space",
          inactiveIcon: Icon(Icons.diversity_2_outlined),
          activeForegroundColor: _accentColor,
        ),
      ),
      PersistentTabConfig(
        screen: const MemberProfileScreen(),
        item: ItemConfig(
          icon: const Icon(Icons.person),
          title: "Profile",
          inactiveIcon: Icon(Icons.person_outline),
          activeForegroundColor: _accentColor,
        ),
      ),
    ];

    return PersistentTabView(
      tabs: tabs(),
      navBarBuilder: (navBarConfig) => Style12BottomNavBar(navBarConfig: navBarConfig),
    );
  }
}
