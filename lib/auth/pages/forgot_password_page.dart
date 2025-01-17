// import 'package:flutter/material.dart';
// import 'package:pfc_app/auth/service/auth_service.dart';
//
// import '../settings/constants.dart';
// import '../settings/global_tools.dart';
//
// class ForgotPasswordPage extends StatefulWidget {
//   const ForgotPasswordPage({super.key});
//
//   @override
//   State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
// }
//
// class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
//   final TextEditingController _emailController = TextEditingController();
//   final AuthService _auth = AuthService(popUp);
//
//   @override
//   void dispose() {
//     super.dispose();
//     _emailController.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(),
//       body: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Text("Recuperar senha", style: textStyleTitle),
//               const SizedBox(height: 100),
//               const Text(
//                 "Digite o seu e-mail abaixo para receber as instruções de "
//                 "recuperação de senha. ",
//               ),
//               const SizedBox(height: 15),
//               styledTextField("Email", _emailController, false),
//               const SizedBox(height: 15),
//               ElevatedButton(
//                 onPressed: _enviarEmail,
//                 child: const Text("Enviar email"),
//               ),
//               const SizedBox(height: 150),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _enviarEmail() async {
//     await _auth.sendPasswordResetLink(_emailController.text);
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content:
//             Text("Um email para reset de password foi enviado no seu email"),
//       ),
//     );
//     Navigator.pop(context);
//   }
// }
