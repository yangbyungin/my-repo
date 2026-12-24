import 'package:intl/intl.dart';

class AppDateTime {
  static String nowIso() => DateTime.now().toIso8601String();

  static String todayKey([DateTime? now]) {
    final value = now ?? DateTime.now();
    return DateFormat('yyyy-MM-dd').format(value);
  }

  static String formatDateTime(DateTime value) {
    return DateFormat('yyyy-MM-dd HH:mm').format(value);
  }

  static String formatDate(DateTime value) {
    return DateFormat('yyyy-MM-dd').format(value);
  }

  static DateTime? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  static DateTime startOfDay(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  static DateTime endOfDay(DateTime value) {
    return DateTime(value.year, value.month, value.day, 23, 59, 59, 999);
  }
}
