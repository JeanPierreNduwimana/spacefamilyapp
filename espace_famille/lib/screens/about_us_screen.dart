import 'package:espace_famille/widgets/buttons.dart';
import 'package:espace_famille/widgets/buttons_busy_gate.dart';
import 'package:espace_famille/widgets/shared_app_bar.dart';
import 'package:flutter/material.dart';

import '../generated/l10n.dart';
import '../utils/form_controllers.dart';
import '../widgets/widget_service.dart';

class AboutUsScreen extends StatefulWidget {
  const AboutUsScreen({super.key});

  @override
  State<AboutUsScreen> createState() => _AboutUsScreenState();
}

WidgetService _designService = WidgetService();

class _AboutUsScreenState extends State<AboutUsScreen> {
  final ButtonsBusyGate _gate = ButtonsBusyGate();

  @override
  void dispose() {
    _gate.dispose();
    FormController().clearFeedbackController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    // Fonction pour afficher le Dialog pour les suggestions
    void _showFeedbackDialog() {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: !isDarkMode ? Colors.white : null,
            title: Text(S.of(context).dialogUserSuggestionsTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(S.of(context).dialogUserSuggestionsSubTitle, style: const TextStyle(fontSize: 14)),
                const SizedBox(height: 12),
                TextField(
                  controller: FormController.feedbackMessage_controller,
                  cursorColor: Colors.cyan,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: S.of(context).labelHintMessage,
                    border: const OutlineInputBorder(),
                    focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.cyan, width: 1.0)),
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              MainButton(
                busyGate: _gate,
                onPressed: () async {
                  Navigator.of(context).pop();
                },
                buttonLabel: S.of(context).buttonCancel,
                mainButton: false,
                foregroundColor: Colors.cyan,
                backgroundColor: Colors.grey.shade200,
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                borderRadius: 12,
              ),
              MainButton(
                busyGate: _gate,
                onPressed: () async {
                  FormController().clearFeedbackController();
                  Navigator.of(context).pop();
                },
                buttonLabel: S.of(context).buttonSend,
                foregroundColor: Colors.white,
                backgroundColor: Colors.cyan,
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                borderRadius: 12,
              ),
            ],
          );
        },
      );
    }

    return Scaffold(
      appBar: SharedAppBar(title: S.of(context).appBaraboutUsPageTitle, titleColor: Colors.cyan),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                height: 80,
                width: 80,
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/cat_profile_img.jpg',
                    semanticLabel: 'Image du profil',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(S.of(context).AboutUsText, style: const TextStyle(fontSize: 16), textAlign: TextAlign.center),
              const SizedBox(height: 20),
              MainButton(
                busyGate: _gate,
                onPressed: () async => _showFeedbackDialog(),
                buttonLabel: S.of(context).buttonSendCommentOrSuggestions,
                backgroundColor: Colors.cyan,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                borderRadius: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
