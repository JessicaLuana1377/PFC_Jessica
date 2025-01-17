import 'package:flutter/material.dart';
import 'package:pfc_app/core/utils/command.dart';
import 'package:pfc_app/core/utils/result.dart';

// late final Command0<void, String> logInWithGoogleCommand;

class PopUp extends ChangeNotifier {
  bool isRunning = false;

  void showPopup(BuildContext context, String message, String title,
      Function() action) async {
    // if (isRunning) {
    //   return;
    // }
    // isRunning = true;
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
