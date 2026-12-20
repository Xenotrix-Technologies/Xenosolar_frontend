import 'package:intl/intl.dart';

String formatDate(String date, String inputFormat, String outputFormat) {
  try {
    DateTime parsedDate = DateFormat(inputFormat).parse(date);
    return DateFormat(outputFormat).format(parsedDate);
  } catch (e) {
    print("Error formatting date: $e");
    return date;
  }
}
