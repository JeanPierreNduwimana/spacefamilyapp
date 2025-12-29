import 'dart:async';

import 'package:espace_famille/generated/l10n.dart';
import 'package:espace_famille/widgets/buttons.dart';
import 'package:espace_famille/widgets/buttons_busy_gate.dart';
import 'package:flutter/material.dart';

class MessageDisplay {
  static bool showDialogMessageEnabled = false;

  static Future<bool?> showYesOrNoDialog(BuildContext context, String message) async {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final ButtonsBusyGate gate = ButtonsBusyGate();

    return showDialog<bool>(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: !isDarkMode ? Colors.white : null,
              borderRadius: BorderRadius.circular(20),
              boxShadow: !isDarkMode
                  ? [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))]
                  : null,
            ),
            height: 200,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: !isDarkMode ? Colors.black87 : null),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    MainButton(
                      busyGate: gate,
                      onPressed: () async => Navigator.of(context).pop(true),
                      buttonLabel: S.of(context).labelYes,
                      backgroundColor: isDarkMode ? Colors.cyan.shade900 : Colors.cyan,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      borderRadius: 12,
                      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    MainButton(
                      busyGate: gate,
                      onPressed: () async => Navigator.of(context).pop(false),
                      buttonLabel: S.of(context).labelNon,
                      backgroundColor: !isDarkMode ? Colors.white : null,
                      foregroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      borderRadius: 12,
                      bordered: isDarkMode,
                      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Future<BuildContext?> showDialogMessage(BuildContext context, String message) async {
    // prevents that if the dialog is already open, not open another one.
    if (showDialogMessageEnabled) {
      return null;
    }
    showDialogMessageEnabled = true;

    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final completer = Completer<BuildContext?>();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        completer.complete(context);
        return AlertDialog(
          backgroundColor: !isDarkMode ? Colors.white : null, // Set background color to white
          title: Align(alignment: Alignment.centerLeft, child: Icon(Icons.info)),
          content: Text(message, style: TextStyle(color: isDarkMode ? Colors.white : Colors.black)),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                showDialogMessageEnabled = false;
                Navigator.of(context).pop();
              },
              child: const Text('OK', style: TextStyle(color: Colors.cyan)),
            ),
          ],
        );
      },
    );

    return completer.future;
  }

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSnackBarMessage({
    required String message,
    required BuildContext buildContext,
    int? duration,
  }) {
    final messenger = ScaffoldMessenger.of(buildContext);

    return ScaffoldMessenger.of(buildContext).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: duration ?? 3),
        action: SnackBarAction(label: 'Ok', onPressed: () => messenger.hideCurrentSnackBar()),
      ),
    );
  }

  static Widget displayMessageWithFAB(String message) {
    return SizedBox(
      width: double.infinity, // prend toute la largeur disponible
      child: FloatingActionButton.extended(
        backgroundColor: Colors.grey.shade100,
        foregroundColor: Colors.black,
        onPressed: null,
        label: Text(message, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.info),
      ),
    );
  }
}
