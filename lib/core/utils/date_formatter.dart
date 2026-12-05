import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static String chatTime(DateTime time, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final today = DateTime(current.year, current.month, current.day);
    final day = DateTime(time.year, time.month, time.day);
    final difference = today.difference(day).inDays;

    if (difference <= 0) return DateFormat.jm().format(time);
    if (difference == 1) return 'Yesterday';
    if (difference < 7) return DateFormat.E().format(time);
    return DateFormat('dd/MM/yy').format(time);
  }
}
