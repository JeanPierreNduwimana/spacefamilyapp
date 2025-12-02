import 'package:espace_famille/generated/l10n.dart';
import 'package:intl/intl.dart';

class Helpers {
  Helpers();

  String formatDate(DateTime dateToFormat, {bool inText = false}) {
    try {
      if (inText) {
        return DateFormat('d MMMM yyyy', Intl.getCurrentLocale()).format(dateToFormat);
      }
      return '${dateToFormat.day}/${dateToFormat.month}/${dateToFormat.year}';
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

  List<T> sortThisList<T, R>(List<T> listToSort, {required R Function(T) sortBy, bool ascending = true}) {
    listToSort.sort((a, b) {
      final aValue = sortBy(a);
      final bValue = sortBy(b);

      // Handle nulls first
      if (aValue == null && bValue == null) return 0;
      if (aValue == null) return ascending ? -1 : 1;
      if (bValue == null) return ascending ? 1 : -1;

      // Handle bool separately
      if (aValue is bool && bValue is bool) {
        return ascending ? (aValue == bValue ? 0 : (aValue ? 1 : -1)) : (aValue == bValue ? 0 : (aValue ? -1 : 1));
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
