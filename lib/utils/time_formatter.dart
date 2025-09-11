import 'package:intl/intl.dart';

String formatTimeFromUtc(String utcString) {
  try {
    final dateTime =
        DateTime.parse(utcString).toLocal();
    final formatter = DateFormat.jm();
    return formatter.format(dateTime);
  } catch (e) {
    return '';
  }
}

String formatDateFromUtc(String utcString, {String format = 'yMMMMd'}) {
  try {
    final dateTime = DateTime.parse(utcString).toLocal();
    final formatter = DateFormat(format);
    return formatter.format(dateTime);
  } catch (e) {
    return '';
  }
}

