import 'package:flutter/cupertino.dart';

class FormController {
  static TextEditingController usernameController = TextEditingController();
  static TextEditingController passwordController = TextEditingController();
  static TextEditingController passwordConfirmController = TextEditingController();
  static TextEditingController dateController = TextEditingController();
  static TextEditingController controllercommentRepondre = TextEditingController();
  static TextEditingController controllerPostContent = TextEditingController();
  static TextEditingController foodNameController = TextEditingController();
  static TextEditingController foodDescrController = TextEditingController();
  static TextEditingController foodQuantitytController = TextEditingController();
  static TextEditingController profileDisplayNameController = TextEditingController();
  static TextEditingController profileDescriptionController = TextEditingController();
  static TextEditingController feedbackMessageController = TextEditingController();

  FormController();

  static void clearSignInControllers() {
    usernameController.clear();
    passwordController.clear();
  }

  static void clearSignUpControllers() {
    clearSignInControllers();
    passwordConfirmController.clear();
    dateController.clear();
  }

  static void clearPostControllers() {
    controllerPostContent.clear();
  }

  static void clearReplyController() {
    controllercommentRepondre.clear();
  }

  static void clearQuickAddControllers() {
    foodNameController.clear();
    foodDescrController.clear();
    foodQuantitytController.text = '0';
  }

  void clearProfileControllers() {
    profileDisplayNameController.text = '';
    profileDescriptionController.text = '';
  }

  void clearFeedbackController() {
    feedbackMessageController.text = '';
  }
}
