import 'dart:io';
import 'dart:math';
import 'package:espace_famille/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class SharedHelpers {
  SharedHelpers();
  DateTime? _selectedDate;
  Image? uploadedImage;

  Future<String> getDatepicker(
      BuildContext context, Color primaryColor, bool wihFutureDates) async {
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
            ),
            dialogBackgroundColor:
                Colors.white, // Background color of the dialog
            scaffoldBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null && pickedDate != _selectedDate) {
      _selectedDate = pickedDate;
      return "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
    } else {
      return "";
    }
  }

  //region Ici se trouve les méthodes utilisé par les widgets dans cette classe
  Future<File?> getImage() async {
    ImagePicker picker = ImagePicker();
    XFile? pickedImage = await picker.pickImage(source: ImageSource.gallery);
    String? imagePath = pickedImage!.path;

    if (imagePath != "") {
      return File(imagePath);
    }

    return null;
  }

  void removeImage(StateSetter setState) {
    uploadedImage = null;
    setState(() {});
  }

  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showMessage(
      {required String message,
      required BuildContext buildContext,
      int? duration}) {
    return ScaffoldMessenger.of(buildContext).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: duration ?? 3),
      ),
    );
  }

  //verification booléen de longueur maximale des description des tache
  String maximumString(String descrTache, int max) {
    if (descrTache.length > max) {
      String stringAEnvoyer = '';
      int index = 0;
      while (index < max) {
        stringAEnvoyer += descrTache[index];
        index++;
      }
      return ('$stringAEnvoyer...');
    } else {
      return descrTache;
    }
  }

  String randomDefaultProfileImage() {
    //les images par default sont nommé de 1 à 5 .jpg
    //Donc on retourne un chiffre aléatoire correspondant à un image
    int imageName = Random().nextInt(4) + 1;
    return 'assets/images/default_profile_pictures/$imageName.jpg';
  }

  String formatDate(DateTime date) {
    try {
      //final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'date error';
    }
  }

  String displayTimeDuration(DateTime dateToDisplay) {
    final now = DateTime.now();
    final difference = now.difference(dateToDisplay);

    if (difference.inHours < 1) {
      return S.current.minutes(difference.inMinutes);
    } else if (difference.inHours < 24) {
      return S.current.hours(difference.inHours);
    } else if (difference.inDays < 7) {
      return S.current.days(difference.inDays);
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return S.current.weeks(weeks);
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return S.current.months(months);
    } else {
      final years = (difference.inDays / 365).floor();
      return S.current.years(years);
    }
  }

  List<T> sortThisList<T, R>(List<T> listToSort,
      {required R Function(T) sortBy, bool ascending = true}) {
    listToSort.sort((a, b) {
      final aValue = sortBy(a);
      final bValue = sortBy(b);

      // Handle nulls first
      if (aValue == null && bValue == null) return 0;
      if (aValue == null) return ascending ? -1 : 1;
      if (bValue == null) return ascending ? 1 : -1;

      // Handle bool separately
      if (aValue is bool && bValue is bool) {
        return ascending
            ? (aValue == bValue ? 0 : (aValue ? 1 : -1))
            : (aValue == bValue ? 0 : (aValue ? -1 : 1));
      }

      // Handle Comparable types (int, double, String, DateTime, etc.)
      if (aValue is Comparable && bValue is Comparable) {
        return ascending ? aValue.compareTo(bValue) : bValue.compareTo(aValue);
      }

      // Unsupported type — leave order unchanged
      return 0;
    });

    return listToSort;
  }
}
