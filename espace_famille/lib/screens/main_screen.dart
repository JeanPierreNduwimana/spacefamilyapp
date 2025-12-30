import 'package:espace_famille/screens/flyer_foods/flyer_foods_list.dart';
import 'package:espace_famille/screens/food_screens/food_list_by_type_screen.dart';
import 'package:espace_famille/screens/home_page_screens/home_page_screen.dart';
import 'package:espace_famille/screens/member_screens/member_profile_screen.dart';
import 'package:espace_famille/screens/posts_screens/posts_screen.dart';
import 'package:espace_famille/utils/current_user_provider.dart';
import 'package:espace_famille/widgets/loading_circle.dart';
import 'package:flutter/material.dart';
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
        body: Center(child: LoadingCircle(color: _accentColor, size: 24)),
      );
    }
    return PersistentTabView(
      tabs: _tabs(),
      navBarBuilder: (navBarConfig) => Style12BottomNavBar(navBarConfig: navBarConfig),
    );
  }

  List<PersistentTabConfig> _tabs() => [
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
      screen: const FlyerFoodsList(),
      item: ItemConfig(
        icon: const Icon(Icons.storefront),
        title: "Circulaire",
        inactiveIcon: Icon(Icons.storefront_outlined),
        activeForegroundColor: _accentColor,
      ),
    ),
    PersistentTabConfig(
      screen: const FoodListByTypeScreen(),
      item: ItemConfig(
        icon: const Icon(Icons.rice_bowl),
        title: "Grocery",
        inactiveIcon: Icon(Icons.rice_bowl_outlined),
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
  ];
}
