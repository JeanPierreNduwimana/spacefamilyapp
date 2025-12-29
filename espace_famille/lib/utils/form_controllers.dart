import 'package:flutter/cupertino.dart';

class FormController {
  static TextEditingController username_controller = TextEditingController();
  static TextEditingController password_controller = TextEditingController();
  static TextEditingController passwordConfirm_controller = TextEditingController();
  static TextEditingController dateController = TextEditingController();
  static TextEditingController comment_controller = TextEditingController();
  static TextEditingController controllercommentRepondre = TextEditingController();
  static TextEditingController controllerPostContent = TextEditingController();
  static TextEditingController nom_aliment_controller = TextEditingController();
  static TextEditingController descr_aliment_controller = TextEditingController();
  static TextEditingController quantite_aliment_controller = TextEditingController();
  static TextEditingController displayNameProfile_controller = TextEditingController();
  static TextEditingController descriptionProfile_controller = TextEditingController();
  static TextEditingController feedbackMessage_controller = TextEditingController();

  FormController();

  void clearAllControllers() {
    username_controller.text = '';
    password_controller.text = '';
    passwordConfirm_controller.text = '';
    dateController.text = '';
    comment_controller.text = '';
    controllercommentRepondre.text = '';
    controllerPostContent.text = '';
    nom_aliment_controller.text = '';
    descr_aliment_controller.text = '';
    quantite_aliment_controller.text = '';
    displayNameProfile_controller.text = '';
    descriptionProfile_controller.text = '';
    feedbackMessage_controller.text = '';
  }

  void clearProfileControllers() {
    displayNameProfile_controller.text = '';
    descriptionProfile_controller.text = '';
  }

  void clearFeedbackController() {
    feedbackMessage_controller.text = '';
  }
}
