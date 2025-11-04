import 'package:flutter/material.dart';

class DatePicker {
  static Future<String> open(
      BuildContext context, Color primaryColor, bool wihFutureDates) async {
    DateTime? selectedDate;
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(), // Date par défaut
      firstDate:
          wihFutureDates ? DateTime.now() : DateTime(1900), // Date minimale
      lastDate:
          wihFutureDates ? DateTime(2065) : DateTime.now(), // Date maximale
      builder: (context, child) {
        return Theme(
          data: ThemeData(
            //primaryColor: Colors.cyan, // Accent sur les boutons
            colorScheme: isDarkMode
                ? ColorScheme.dark(
                    primary: primaryColor, // Header background color & buttons
                    onPrimary: Colors.black, // Text color on header buttons
                    onSurface: Colors.white, // Text color for dates
                  )
                : ColorScheme.light(
                    primary: primaryColor, // Header background color & buttons
                    onPrimary: Colors.white, // Text color on header buttons
                    onSurface: Colors.black, // Text color for dates
                  ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                  foregroundColor: primaryColor // Button text color
                  ),
            ), // Background color of the dialog
            scaffoldBackgroundColor: Colors.white,
            dialogTheme: DialogThemeData(backgroundColor: Colors.white),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null && pickedDate != selectedDate) {
      selectedDate = pickedDate;
      return "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
    } else {
      return "";
    }
  }
}
