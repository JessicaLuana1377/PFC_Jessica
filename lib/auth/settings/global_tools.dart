// import 'package:flutter/material.dart';
//
// final popUp = PopUp();
//
// class PopUp {
//   static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
//
//   void showPopUp(Widget msg, Widget title) {
//     showDialog(
//       context: navigatorKey.currentState!.overlay!.context,
//       builder: (context) {
//         return AlertDialog(
//           title: title,
//           content: msg,
//           actions: <Widget>[
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//               child: const Text('Ok'),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }
