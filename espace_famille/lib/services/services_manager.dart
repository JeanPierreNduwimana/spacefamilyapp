import 'package:espace_famille/utils/error_handling.dart';
import 'package:espace_famille/utils/navigation_service.dart';
import 'package:espace_famille/widgets/message_display.dart';
import 'package:flutter/cupertino.dart';

class ServicesManager {
  static Future<void> run(Future<void> Function() action) async {
    BuildContext context = NavigationService.context!;
    try {
      return await action();
    } catch (e) {
      final message = ErrorHandling.getErrorMessage(e);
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
      final message = ErrorHandling.getErrorMessage(e);
      MessageDisplay.showDialogMessage(context, message);
      output = defaultValue;
    }

    return output;
  }
}
