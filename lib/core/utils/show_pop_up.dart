import 'package:flutter/material.dart';

class PopUp {
  void showPopup(BuildContext context, String message, String title,
      Function() action) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: action,
            child: const Text('Ok'),
          ),
        ],
      ),
    );
  }
}
