import 'package:intl/intl.dart';

class FormatDateTime {
 String formatTime(DateTime time) {
  final now = DateTime.now();

  if (time.day == now.day &&
      time.month == now.month &&
      time.year == now.year) {
   return "اليوم، ${DateFormat.jm().format(time)}";
  }

  return DateFormat('dd/MM/yyyy, jm').format(time);
 }
}
