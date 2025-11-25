import 'package:firebase_auth/firebase_auth.dart';

class ErrorHandling {
  static final String _emptyFieldMessage = "This field can not be empty";

  static String? errorUsernameController(String username) {
    if (username.trim() == '') {
      return _emptyFieldMessage;
    }

    if (username.contains(' ')) {
      return 'You username can not contain gaps';
    }

    if (username.trim().length <= 2) {
      return 'Username is too short';
    }
    return null;
  }

  static String? errorEmptyField(String content) {
    if (content == '') {
      return _emptyFieldMessage;
    }
    return null;
  }

  static String? errorpasswordController(String password, String confirmPassword) {
    if (password.trim() == '') {
      return _emptyFieldMessage;
    }
    if (password.trim().length <= 3) {
      return 'Your password is too short';
    }
    if (errorpasswordsNotTheSame(password, confirmPassword)) {
      return 'Passwords are not the same';
    }
    return null;
  }

  static String? errorconfirmPasswordController(String password, String confirmPassword) {
    if (confirmPassword == '') {
      return _emptyFieldMessage;
    }
    if (errorpasswordsNotTheSame(password, confirmPassword)) {
      return 'Passwords are not the same';
    }
    return null;
  }

  static bool errorpasswordsNotTheSame(String password, String confirmPassword) {
    if (password != confirmPassword) {
      return true;
    }
    return false;
  }

  static String getErrorMessage(Object e) {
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
        // return "Erreur d'authentification: ${e.message}";
        return 'Sorry, there is an error';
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
        //return e.message ?? e.code;
        return 'Sorry, there is an error';
    }
  }
}
