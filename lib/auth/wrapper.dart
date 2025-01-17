// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:pfc_app/auth/pages/log_in_page.dart';
// import 'package:pfc_app/auth/pages/verification_page.dart';
// import 'package:pfc_app/main.dart';
//
// import '../home/home_page.dart';
//
// class Wrapper extends StatefulWidget {
//   const Wrapper({super.key});
//
//   @override
//   State<Wrapper> createState() => _WrapperState();
// }
//
// class _WrapperState extends State<Wrapper> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: StreamBuilder(
//         stream: FirebaseAuth.instance.authStateChanges(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(
//               child: CircularProgressIndicator(),
//             );
//           } else if (snapshot.hasError) {
//             return const Center(child: Text("Erro"));
//           } else {
//             if (snapshot.data == null) {
//               return const LogInPage();
//             } else {
//               if (snapshot.data?.emailVerified == true) return const HomePage();
//               return const VerificationPage();
//             }
//           }
//         },
//       ),
//     );
//   }
// }
