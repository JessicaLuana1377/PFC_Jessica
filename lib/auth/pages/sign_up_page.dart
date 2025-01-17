// import 'package:flutter/material.dart';
// import 'package:pfc_app/auth/pages/log_in_page.dart';
// import 'package:pfc_app/auth/service/auth_service.dart';
//
// import '../settings/constants.dart';
// import '../settings/global_tools.dart';
//
// class SignUpPage extends StatefulWidget {
//   const SignUpPage({super.key});
//
//   @override
//   State<SignUpPage> createState() => _SignUpPageState();
// }
//
// class _SignUpPageState extends State<SignUpPage> {
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//
//   final AuthService _auth = AuthService(popUp);
//
//   @override
//   void dispose() {
//     super.dispose();
//     _nameController.dispose();
//     _emailController.dispose();
//     _passwordController.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Text("Criar conta", style: textStyleTitle),
//               const SizedBox(height: 50.0),
//               styledTextField("Nome", _nameController, false),
//               const SizedBox(height: 10.0),
//               styledTextField("Email", _emailController, false),
//               const SizedBox(height: 10.0),
//               styledTextField("Senha", _passwordController, true),
//               const SizedBox(height: 20),
//               ElevatedButton(
//                 onPressed: _singUp,
//                 child: const Text("Criar conta"),
//               ),
//               const SizedBox(height: 10),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Text("Já possui uma conta? "),
//                   InkWell(
//                     onTap: () {
//                       goToLogIn(context);
//                     },
//                     child: const Text(
//                       "Entrar",
//                       style: TextStyle(
//                           fontWeight: FontWeight.bold, color: linkColor),
//                     ),
//                   )
//                 ],
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   goToLogIn(BuildContext context) => Navigator.push(
//       context, MaterialPageRoute(builder: (context) => const LogInPage()));
//
//   Future<void> _singUp() async {
//     if (_emailController.text.isNotEmpty &&
//         _passwordController.text.isNotEmpty &&
//         _nameController.text.isNotEmpty) {
//       await _auth.createUserWithEmailAndPassword(_nameController.text,
//           _emailController.text, _passwordController.text);
//     } else {
//       popUp.showPopUp(
//           const Text("Preencha todos os campos para realizar criar uma conta."),
//           const Text("Erro"));
//     }
//   }
// }
