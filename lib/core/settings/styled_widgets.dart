import 'package:flutter/material.dart';

const TextStyle textStyleTitle = TextStyle(
  fontWeight: FontWeight.bold,
  fontSize: 40,
);

Widget styledTextField(
    String text, TextEditingController controller, bool obscureText) {
  return TextField(
    controller: controller,
    decoration: InputDecoration(
      border: const OutlineInputBorder(),
      hintText: text,
      fillColor: Colors.white,
      filled: true,
    ),
    obscureText: obscureText,
  );
}
