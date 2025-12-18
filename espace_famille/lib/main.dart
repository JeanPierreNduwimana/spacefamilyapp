import 'package:espace_famille/screens/food_screens/food_list_by_type_screen.dart';
import 'package:espace_famille/screens/home_page_screen.dart';
import 'package:espace_famille/screens/household_screens/household_profile_screen.dart';
import 'package:espace_famille/screens/member_screens/member_profile_screen.dart';
import 'package:espace_famille/screens/member_screens/member_profile_edit_screen.dart';
import 'package:espace_famille/screens/posts_screens/posts_screen.dart';
import 'package:espace_famille/screens/signin_screen.dart';
import 'package:espace_famille/screens/signup_screen.dart';
import 'package:espace_famille/screens/notification_screen.dart';
import 'package:espace_famille/screens/main_screen.dart';
import 'package:espace_famille/utils/current_user_provider.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'generated/l10n.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(ChangeNotifierProvider(create: (_) => CurrentUserProvider(), child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''), // English, no country code
        Locale('fr', ''), // Spanish, no country code
      ],
      title: 'Flutter Demo',
      theme: ThemeData.light(), // Mode clair
      darkTheme: ThemeData.dark(), // Mode sombre
      themeMode: ThemeMode.system, // Hérite le mode du système
      navigatorKey: NavigationService.navigatorKey,
      home: const MainScreen(),
      routes: {
        '/accfam': (context) => const PostsScreen(),
        '/liste_epicerie': (context) => const FoodListByTypeScreen(),
        '/connexion': (context) => const SignInScreen(),
        '/inscription': (context) => const SignUpScreen(),
        '/acceuil': (context) => const HomePageScreen(),
        '/app_options': (context) => const MemberProfileScreen(),
        '/edit_profile': (context) => const MemberProfileEditScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/household_profile': (context) => const HouseholdProfileScreen(),
      },
    );
  }
}
