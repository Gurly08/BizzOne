import 'package:intl/intl.dart';

class Helpers {
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(dateTime);
  }

  static DateTime parseDateTime(String dateTimeString) {
    return DateFormat('yyyy-MM-dd HH:mm:ss').parse(dateTimeString);
  }

  static String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  static String getInitials(String name) {
    final names = name.split(' ');
    if (names.length > 1) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    }
    return name.length >= 2 ? name.substring(0, 2).toUpperCase() : name.toUpperCase();
  }

  static String formatDisplayDateTime(String dateTimeString) {
    final dateTime = parseDateTime(dateTimeString);
    return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
  }
}