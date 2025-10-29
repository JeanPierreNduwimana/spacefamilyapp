import 'package:flutter/material.dart';

enum NavType { pushReplacement, pushRemoveUntil }

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static BuildContext? get context => navigatorKey.currentContext;

  static Future<T?> push<T>(Route<T> route) {
    return navigatorKey.currentState!.push(route);
  }

  static void pop<T extends Object?>([T? result]) {
    navigatorKey.currentState!.pop(result);
  }

  static Future navigateTo(Widget screen, {NavType? navType}) {
    switch (navType) {
      case NavType.pushReplacement:
        return Navigator.pushReplacement(
          context!,
          MaterialPageRoute(builder: (context) => screen),
        );

      case NavType.pushRemoveUntil:
        return Navigator.pushAndRemoveUntil(
          context!,
          MaterialPageRoute(builder: (context) => screen),
          (Route<dynamic> route) => false,
        );

      default:
        return Navigator.push(
          context!,
          MaterialPageRoute(builder: (context) => screen),
        );
    }
  }
}
