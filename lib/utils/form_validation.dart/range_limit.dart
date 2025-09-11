import 'package:flutter/services.dart';

class RangeLimitingTextInputFormatter extends TextInputFormatter {
  RangeLimitingTextInputFormatter(this.minLength, this.maxLength);

  final int minLength;
  final int maxLength;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.length < minLength || newValue.text.length > maxLength) {
      return oldValue;
    }
    return newValue;
  }
}