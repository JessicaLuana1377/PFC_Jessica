// import 'package:flutter/material.dart';
// import 'package:pfc_app/auth/pages/forgot_password_page.dart';
// import 'package:pfc_app/auth/pages/sign_up_page.dart';
// import 'package:pfc_app/auth/service/auth_service.dart';
// import 'package:pfc_app/auth/settings/constants.dart';
//
// import '../settings/global_tools.dart';
//
// class LogInPage extends StatefulWidget {
//   const LogInPage({super.key});
//
//   @override
//   State<LogInPage> createState() => _LogInPageState();
// }
//
// class _LogInPageState extends State<LogInPage> {
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   bool isLoading = false;
//
//   final AuthService _auth = AuthService(popUp);
//
//   @override
//   void dispose() {
//     super.dispose();
//     _passwordController.dispose();
//     _emailController.dispose();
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
//               const Text("Login", style: textStyleTitle),
//               const SizedBox(height: 50.0),
//               styledTextField("Email", _emailController, false),
//               const SizedBox(height: 10.0),
//               styledTextField("Senha", _passwordController, true),
//               const SizedBox(height: 5),
//               Align(
//                 alignment: Alignment.centerRight,
//                 child: InkWell(
//                   onTap: () {
//                     goToForgotPassword(context);
//                   },
//                   child: const Text(
//                     "Esqueceu a senha?",
//                     style: TextStyle(
//                         fontWeight: FontWeight.bold, color: linkColor),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               ElevatedButton(
//                 onPressed: _logIn,
//                 child: const Text("Entrar"),
//               ),
//               const SizedBox(height: 10),
//               isLoading
//                   ? const CircularProgressIndicator()
//                   : ElevatedButton(
//                       onPressed: _logInWithGoogle,
//                       child: const Text("Entrar com o Google"),
//                     ),
//               const SizedBox(height: 15),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Text("Ainda não tem uma conta?"),
//                   InkWell(
//                     onTap: () {
//                       goToSignUp(context);
//                     },
//                     child: const Text(
//                       " Criar conta",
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
//   goToSignUp(BuildContext context) => Navigator.push(
//       context, MaterialPageRoute(builder: (context) => const SignUpPage()));
//   goToForgotPassword(BuildContext context) => Navigator.push(context,
//       MaterialPageRoute(builder: (context) => const ForgotPasswordPage()));
//
//   Future<void> _logIn() async {
//     if (_emailController.text.isNotEmpty &&
//         _passwordController.text.isNotEmpty) {
//       await _auth.logInWithEmailAndPassword(
//           _emailController.text, _passwordController.text);
//     } else {
//       popUp.showPopUp(
//           const Text("Preencha todos os campos para realizar o login."),
//           const Text("Erro"));
//     }
//   }
//
//   Future<void> _logInWithGoogle() async {
//     setState(() {
//       isLoading = true;
//     });
//     await _auth.logInWithGoogle();
//     setState(() {
//       isLoading = false;
//     });
//   }
// }
