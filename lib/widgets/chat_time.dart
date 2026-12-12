// Short day and time texts for the doctor chat ("Today", "14:05", "Dec 3").

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show DateFormat;
import '../l10n/strings.dart';

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String chatTime(BuildContext context, DateTime t) =>
    DateFormat.jm(context.langCode).format(t);

String chatDay(BuildContext context, DateTime t) {
  final now = DateTime.now();
  if (isSameDay(t, now)) return context.tr('tele_today');
  if (isSameDay(t, DateTime(now.year, now.month, now.day - 1))) {
    return context.tr('tele_yesterday');
  }
  return DateFormat.yMMMd(context.langCode).format(t);
}

// In the lists: the time today, the day before that.
String chatListTime(BuildContext context, DateTime t) =>
    isSameDay(t, DateTime.now()) ? chatTime(context, t) : chatDay(context, t);
