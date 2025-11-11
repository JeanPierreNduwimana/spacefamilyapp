import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

class ServicesManager {
  static Future<void> run(Future<void> Function() action) async {
    BuildContext context = NavigationService.context!;
    try {
      return await action();
    } catch (e) {
      final message = _getMessage(e);
      MessageDisplay.showDialogMessage(context, message);
    }
  }

  static Future<T> runWithResult<T>(
    Future<T> Function() action, {
    required T defaultValue,
  }) async {
    BuildContext context = NavigationService.context!;
    late T output;

    try {
      output = await action();
    } catch (e) {
      final message = _getMessage(e);
      MessageDisplay.showDialogMessage(context, message);
      output = defaultValue;
    }

    return output;
  }

  static String _getMessage(Object e) {
    if (e is FirebaseAuthException) {
      return _mapAuthError(e);
    } else if (e is FirebaseException) {
      return _mapFirebaseError(e);
    } else {
      return "Erreur inconnue!";
    }
  }

  static String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return "Utilisateur introuvable";
      case 'wrong-password':
        return "Mot de passe incorrect";
      case 'email-already-in-use':
        return "Email déjà utilisé";
      case 'invalid-email':
        return "Adresse email invalide";
      case 'weak-password':
        return "Mot de passe trop faible";
      case "invalid-credential":
        return "Vos identifiants sont incorrects";
      case "network-request-failed":
        return "Erreur de connection.\nVeuillez verifier votre réseau.";
      default:
        return "Erreur d'authentification: ${e.message}";
    }
  }

  static String _mapFirebaseError(FirebaseException e) {
    switch (e.code) {
      // Firestore
      case 'unavailable':
        return "Vérifiez votre connexion réseau";
      case 'permission-denied':
        return "Vous n'avez pas les permissions nécessaires";
      case 'more-than-1-hoousehold-with-same-code':
        return "Une erreur est survenu lors de la recherche de ce ménage";

      // Storage
      case 'object-not-found':
        return "Fichier introuvable";
      case 'unauthorized':
        return "Accès non autorisé au fichier";
      case 'cancelled':
        return "Opération annulée";

      default:
        return e.message ?? e.code;
    }
  }

  /// Retourne `true` si l'appareil est connecté à Internet (réseau OK + internet OK).
  /// Retourne `false` si pas de connexion du tout, ou si le réseau est connecté mais que l'Internet ne répond pas.
  static Future<bool> verifyConnection() async {
    final List<ConnectivityResult> connectivityResults =
        await Connectivity().checkConnectivity();

    // if no network connection
    if (connectivityResults.contains(ConnectivityResult.none)) {
      return false;
    }

    // Attempts to contact a reliable server to verify actual internet access
    try {
      final result = await InternetAddress.lookup('google.com');
      if (result.isNotEmpty && result.first.rawAddress.isNotEmpty) {
        return true; // Network OK
      }
    } on SocketException catch (_) {
      return false; // No acces to Network
    }

    return false; // Par défaut, pas d'accès Internet
  }
}
