import 'package:flutter/services.dart';

class NoLeadingZeroFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text;

    // Remove leading zeros
    while (newText.startsWith('0') && newText.length > 1) {
      newText = newText.substring(1);
    }

    // If user types only zero, clear it
    if (newText == '0') {
      newText = '';
    }

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
