import 'package:espace_famille/utils/error_handling.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:flutter/cupertino.dart';

class RequestHandler {
  static Future<void> run(Future<void> Function() action) async {
    try {
      return await action();
    } catch (e) {
      final message = ErrorHandling.getErrorMessage(e);
      //TODO: send an error message here
      //MessageDisplay.showDialogMessage(context, message);
    }
  }

  static Future<T> runWithResult<T>(Future<T> Function() action, {required T defaultValue}) async {
    late T output;

    try {
      output = await action();
    } catch (e) {
      final message = ErrorHandling.getErrorMessage(e);
      //TODO: send an error message here
      //MessageDisplay.showDialogMessage(context, message);
      output = defaultValue;
    }

    return output;
  }
}
