String formatIndianPhoneNumber(String input) {
  String number = input.replaceAll(RegExp(r'[^\d+]'), '');

  if (number.startsWith('+91')) {
    number = number.substring(3);
  } else if (number.startsWith('91') && number.length > 10) {
    number = number.substring(2);
  }

  if (number.length == 10) {
    return '91$number';
  } else if (number.isNotEmpty) {
    return number;
  } else {
    return '';
  }
}
