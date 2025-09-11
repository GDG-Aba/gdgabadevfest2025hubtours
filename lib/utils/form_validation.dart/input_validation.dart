class InputValidation {
  static bool isValidIDNumber(String input) {
    RegExp regex = RegExp(r'^\d{11}$');
    return regex.hasMatch(input);
  }

  static bool isValidAccountNumber(String input) {
    RegExp regex = RegExp(r'^\d{10}$');
    return regex.hasMatch(input);
  }

  static bool isValidEmail(String input) {
    return input.isNotEmpty &&
        RegExp(r"^[\w\.-]+@[\w\.-]+\.\w+$").hasMatch(input);
  }

  static bool isValidpassword(String input) {
    return input.isNotEmpty && input.length >= 8;
  }

  static bool isValidText(String input) {
    RegExp regex = RegExp(r'^[a-zA-Z\s]+$');
    return regex.hasMatch(input);
  }

  static bool isValidAmount(String input) {
    RegExp regex = RegExp(r'^\d+(\.\d{1,2})?$');
    return regex.hasMatch(input);
  }

  static bool isValidPhoneNumber(String input) {
    if (input.length == 10 && RegExp(r'^\d{10}$').hasMatch(input)) {
      return true;
    } else {
      return false;
    }
  }

  static bool isPasscodeValid(String input) {
    // Remove any non-digit characters just in case
    String cleaned = input.replaceAll(RegExp(r'[^0-9]'), '');

    if (cleaned.length == 6) {
      return true; // Return as is
    } else {
      return false; // Invalid input
    }
  }
}
