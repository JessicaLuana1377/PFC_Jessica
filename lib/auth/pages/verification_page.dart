// import 'dart:async';
//
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:pfc_app/auth/pages/log_in_page.dart';
// import 'package:pfc_app/auth/service/auth_service.dart';
//
// import '../settings/constants.dart';
// import '../settings/global_tools.dart';
// import '../wrapper.dart';
//
// class VerificationPage extends StatefulWidget {
//   const VerificationPage({super.key});
//
//   @override
//   State<VerificationPage> createState() => _VerificationPageState();
// }
//
// class _VerificationPageState extends State<VerificationPage> {
//   final AuthService _auth = AuthService(popUp);
//   late Timer timer;
//
//   @override
//   void initState() {
//     super.initState();
//     _auth.sendEmailVerificationLink();
//     timer = Timer.periodic(
//       const Duration(seconds: 5),
//       (timer) {
//         FirebaseAuth.instance.currentUser?.reload();
//         if (FirebaseAuth.instance.currentUser!.emailVerified == true) {
//           timer.cancel();
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => const Wrapper()),
//           );
//         }
//       },
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(
//           onPressed: () {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (context) => const LogInPage()),
//             );
//           },
//           icon: const Icon(CupertinoIcons.arrow_left),
//         ),
//       ),
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Text(
//                 "Verificação de email",
//                 style: textStyleTitle,
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 100),
//               const Text(
//                 "O email de verificação foi enviado. Se você não "
//                 "recebeu clique no botão abaixo para reenviar o email.",
//               ),
//               const SizedBox(height: 15),
//               ElevatedButton(
//                 onPressed: () {
//                   _auth.sendEmailVerificationLink();
//                 },
//                 child: const Text(
//                   "Reenviar email",
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
