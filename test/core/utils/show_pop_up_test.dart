// import 'package:flutter/material.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:pfc_app/core/utils/show_pop_up.dart';
//
// final PopUp _popUp = PopUp();
// bool _actionExecuted = false;
// void popUpOkButtonAction() {
//   _actionExecuted = true;
// }
//
// void main() {
//   testWidgets("Popup deve aparecer na tela", (WidgetTester tester) async {
//     await tester.pumpWidget(MaterialApp(
//       home: Scaffold(
//         body: Builder(
//           builder: (context) => Center(
//             child: ElevatedButton(
//                 onPressed: () {
//                   _popUp.error(context, "teste da função showPopUp", "Teste",
//                       popUpOkButtonAction);
//                 },
//                 child: const Text("Show Pop Up")),
//           ),
//         ),
//       ),
//     ));
//     expect(find.text("Teste"), findsNothing);
//
//     await tester.tap(find.text("Show Pop Up"));
//     await tester.pumpAndSettle();
//
//     expect(find.text("Teste"), findsOneWidget);
//     var okButton = find.text("Ok");
//     expect(okButton, findsOneWidget);
//     await tester.tap(okButton);
//     expect(_actionExecuted, true);
//   });
// }
