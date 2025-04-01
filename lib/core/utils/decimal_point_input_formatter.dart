import 'package:flutter/services.dart';

class DecimalTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String newText = newValue.text.replaceAll(
      ',',
      '.',
    ); // Substitui vírgula por ponto

    if (RegExp(r'^-?[0-9]*[.]?[0-9]*$').hasMatch(newText)) {
      return newValue.copyWith(text: newText);
    }

    return oldValue;
  }
}
