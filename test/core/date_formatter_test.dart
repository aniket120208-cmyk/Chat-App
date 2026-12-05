import 'package:chat_app1/core/utils/date_formatter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

void main() {
  final now = DateTime(2024, 6, 20, 15, 30);

  test('shows the time for messages from today', () {
    final time = DateTime(2024, 6, 20, 9, 5);

    expect(DateFormatter.chatTime(time, now: now), DateFormat.jm().format(time));
  });

  test('shows Yesterday for the previous day', () {
    expect(
      DateFormatter.chatTime(DateTime(2024, 6, 19, 23, 0), now: now),
      'Yesterday',
    );
  });

  test('shows the weekday within the last week', () {
    final time = DateTime(2024, 6, 16, 10, 0);

    expect(DateFormatter.chatTime(time, now: now), DateFormat.E().format(time));
  });

  test('shows the date for older messages', () {
    expect(
      DateFormatter.chatTime(DateTime(2024, 5, 1, 10, 0), now: now),
      '01/05/24',
    );
  });
}
