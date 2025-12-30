import 'package:flutter/cupertino.dart';

class FormController {
  static TextEditingController username_controller = TextEditingController();
  static TextEditingController password_controller = TextEditingController();
  static TextEditingController passwordConfirm_controller = TextEditingController();
  static TextEditingController dateController = TextEditingController();
  static TextEditingController controllercommentRepondre = TextEditingController();
  static TextEditingController controllerPostContent = TextEditingController();
  static TextEditingController nom_aliment_controller = TextEditingController();
  static TextEditingController descr_aliment_controller = TextEditingController();
  static TextEditingController quantite_aliment_controller = TextEditingController();
  static TextEditingController displayNameProfile_controller = TextEditingController();
  static TextEditingController descriptionProfile_controller = TextEditingController();

  FormController();

  static void clearSignInControllers() {
    username_controller.clear();
    password_controller.clear();
  }

  static void clearSignUpControllers() {
    clearSignInControllers();
    passwordConfirm_controller.clear();
    dateController.clear();
  }

  static void clearPostControllers() {
    controllerPostContent.clear();
  }

  static void clearReplyController() {
    controllercommentRepondre.clear();
  }

  static void clearQuickAddControllers() {
    nom_aliment_controller.clear();
    descr_aliment_controller.clear();
    quantite_aliment_controller.text = '0';
  }

  void clearProfileControllers() {
    displayNameProfile_controller.text = '';
    descriptionProfile_controller.text = '';
  }
}
