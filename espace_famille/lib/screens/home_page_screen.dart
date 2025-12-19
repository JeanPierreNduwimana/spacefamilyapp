import 'package:espace_famille/screens/screen_manager.dart';
import 'package:espace_famille/widgets/shared_app_bar.dart';
import 'package:espace_famille/widgets/shimmers_loading_state_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../generated/l10n.dart';
import '../widgets/widget_service.dart';

class HomePageScreen extends StatefulWidget {
  const HomePageScreen({super.key});

  @override
  State<HomePageScreen> createState() => _HomePageScreenState();
}

WidgetService _designService = WidgetService();
final List<Map<String, String>> categories = [
  {"title": "Espace Famille", "image": "assets/images/naruto.jpg"},
  {"title": "Liste d'Épicerie", "image": "assets/images/naruto.jpg"},
  {"title": "Liste de Tâches", "image": "assets/images/naruto.jpg"},
  {"title": "Liste d'Événements", "image": "assets/images/naruto.jpg"},
  {"title": "Classement des Membres", "image": "assets/images/naruto.jpg"},
];

bool containposts = true;
bool postimageavailable = true;
bool valideAchat1 = false;
bool orgExist = true;
bool isloading = true;

class _HomePageScreenState extends State<HomePageScreen> {
  Future<void> _onRefresh() async {
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp, // Optional
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return UserOnlyScreenManager(
      screenToBuild: (screenContext) => Scaffold(
        appBar: SharedAppBar(
          title: S.of(context).appBarHomePageTitle,
          showProfileAction: true,
          connectionState: screenContext.connectionCheck,
          currentMember: screenContext.member,
        ),
        body: RefreshIndicator(
          onRefresh: _onRefresh,
          color: Colors.cyan,
          child: Center(child: Text('Home page screen')),
        ),
      ),
    );
  }
}
