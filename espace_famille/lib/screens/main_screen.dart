import 'package:espace_famille/screens/household_screens/no_household_screen.dart';
import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/screens/signin_screen.dart';
import 'package:espace_famille/utils/current_user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'home_page_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

bool _initiatingAnimation = true;

class _MainScreenState extends State<MainScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _initiatingAnimation = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CurrentUserProvider>();
    if (_initiatingAnimation || provider.initialWaiting) {
      return _splashScreenAnimationBuild();
    }
    return HomePageScreen();
  }

  Widget _splashScreenAnimationBuild() {
    return Scaffold(
      backgroundColor: const Color(0xff04898a),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
            image:
                DecorationImage(image: AssetImage('assets/images/splash.png'))),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Espace Famille',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('Bienvenue...',
                style: TextStyle(
                    color: Colors.white70, fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }
}
