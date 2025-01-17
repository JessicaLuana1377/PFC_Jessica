// import 'dart:developer';
//
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:google_sign_in/google_sign_in.dart';
//
// import '../settings/global_tools.dart';
//
// class AuthService {
//   final _auth = FirebaseAuth.instance;
//   PopUp popUp;
//
//   AuthService(this.popUp);
//
//   User? get user => _auth.currentUser;
//
//   static const String somethingWentWrong =
//       "Algo deu errado, reinicie o aplicativo.";
//
//   Future<User?> createUserWithEmailAndPassword(
//       String name, String email, String password) async {
//     try {
//       final cred = await _auth.createUserWithEmailAndPassword(
//           email: email, password: password);
//       if (cred.user != null) {
//         cred.user!.updateDisplayName(name);
//       }
//       return cred.user;
//     } on FirebaseAuthException catch (e) {
//       popUp.showPopUp(
//         Text(_getErrorMessage(e.code)),
//         const Text("Error"),
//       );
//     } catch (e) {
//       log(e.toString());
//       popUp.showPopUp(
//         Text(_getErrorMessage(somethingWentWrong)),
//         const Text("Error"),
//       );
//     }
//     return null;
//   }
//
//   Future<void> deleteUserAccount() async {
//     try {
//       await FirebaseAuth.instance.currentUser!.delete();
//     } catch (e) {
//       log(e.toString());
//       popUp.showPopUp(
//         Text(_getErrorMessage(somethingWentWrong)),
//         const Text("Error"),
//       );
//     }
//   }
//
//   Future<User?> logInWithEmailAndPassword(String email, String password) async {
//     try {
//       final cred = await _auth.signInWithEmailAndPassword(
//           email: email, password: password);
//       return cred.user;
//     } on FirebaseAuthException catch (e) {
//       popUp.showPopUp(
//         Text(_getErrorMessage(e.code)),
//         const Text("Error"),
//       );
//     } catch (e) {
//       log(e.toString());
//       popUp.showPopUp(
//         Text(_getErrorMessage(somethingWentWrong)),
//         const Text("Error"),
//       );
//     }
//     return null;
//   }
//
//   Future<UserCredential?> logInWithGoogle() async {
//     try {
//       final googleUser = await GoogleSignIn().signIn();
//       final googleAuth = await googleUser?.authentication;
//
//       final cred = GoogleAuthProvider.credential(
//         idToken: googleAuth?.idToken,
//         accessToken: googleAuth?.accessToken,
//       );
//
//       return await _auth.signInWithCredential(cred);
//     } on FirebaseAuthException catch (e) {
//       popUp.showPopUp(
//         Text(_getErrorMessage(e.code)),
//         const Text("Error"),
//       );
//     } catch (e) {
//       log(e.toString());
//       popUp.showPopUp(
//         Text(_getErrorMessage(somethingWentWrong)),
//         const Text("Error"),
//       );
//     }
//     return null;
//   }
//
//   Future<void> logOut() async {
//     try {
//       await _auth.signOut();
//     } catch (e) {
//       log(e.toString());
//       popUp.showPopUp(
//         Text(_getErrorMessage(somethingWentWrong)),
//         const Text("Error"),
//       );
//     }
//   }
//
//   Future<void> sendEmailVerificationLink() async {
//     try {
//       await _auth.currentUser?.sendEmailVerification();
//     } on FirebaseAuthException catch (e) {
//       popUp.showPopUp(
//         Text(_getErrorMessage(e.code)),
//         const Text("Error"),
//       );
//     } catch (e) {
//       log(e.toString());
//       popUp.showPopUp(
//         Text(_getErrorMessage(somethingWentWrong)),
//         const Text("Error"),
//       );
//     }
//   }
//
//   Future<void> sendPasswordResetLink(String email) async {
//     try {
//       await _auth.sendPasswordResetEmail(email: email);
//     } on FirebaseAuthException catch (e) {
//       popUp.showPopUp(
//         Text(_getSendPasswordEmailErrorMessage(e.code)),
//         const Text("Error"),
//       );
//     } catch (e) {
//       log(e.toString());
//       popUp.showPopUp(
//         Text(_getErrorMessage(somethingWentWrong)),
//         const Text("Error"),
//       );
//     }
//   }
//
//   String _getErrorMessage(String message) {
//     switch (message) {
//       case "email-already-in-use":
//         return "Este e-mail já está em uso.";
//       case "invalid-email":
//         return "O endereço de e-mail informado é inválido.";
//       case "operation-not-allowed":
//         return "A conta não está habilitada.";
//       case "weak-password":
//         return "A senha informada é muito fraca. Sua senha deve ter pelo menos 6 caracteres";
//       case "too-many-requests":
//         return "Você realizou muitas tentativas em um curto período. Aguarde um momento antes de tentar novamente.";
//       case "user-token-expired":
//         return "Sua sessão expirou. Faça login novamente para continuar.";
//       case "network-request-failed":
//         return "Falha na solicitação de rede. Verifique sua conexão com a internet e tente novamente.";
//       case "account-exists-with-different-credential":
//         return "Já existe uma conta associada a este e-mail com credenciais diferentes.";
//       case "invalid-credential":
//         return "As credenciais fornecidas são inválidas ou expiraram.";
//       case "INVALID_LOGIN_CREDENTIALS":
//         return "As credenciais fornecidas são inválidas ou expiraram.";
//       case "user-disabled":
//         return "O usuário correspondente a estas credenciais foi desativado.";
//       case "user-not-found":
//         return "Nenhum usuário encontrado com o e-mail informado.";
//       case "wrong-password":
//         return "A senha fornecida está incorreta ou a conta não possui uma senha configurada.";
//       case "invalid-verification-code":
//         return "O código de verificação fornecido é inválido.";
//       case "invalid-verification-id":
//         return "O ID de verificação fornecido é inválido.";
//       default:
//         return "Ocorreu um erro desconhecido. Tente novamente.";
//     }
//   }
//
//   String _getSendPasswordEmailErrorMessage(String message) {
//     switch (message) {
//       case "auth/invalid-email":
//         return "O endereço de e-mail informado é inválido.";
//       case "auth/missing-android-pkg-name":
//         return "É necessário fornecer o nome do pacote Android se o aplicativo Android for necessário para ser instalado.";
//       case "auth/missing-continue-uri":
//         return "É necessário fornecer uma URL de continuação para prosseguir.";
//       case "auth/missing-ios-bundle-id":
//         return "É necessário fornecer o ID do pacote iOS se um ID da App Store for fornecido.";
//       case "auth/invalid-continue-uri":
//         return "A URL de continuação fornecida é inválida.";
//       case "auth/unauthorized-continue-uri":
//         return "O domínio da URL de continuação não está na lista de permissões. Adicione o domínio à lista de permissões no Console do Firebase.";
//       case "auth/user-not-found":
//         return "Nenhum usuário encontrado com o e-mail informado. (Esta exceção não é mais lançada quando a proteção contra enumeração de e-mail está habilitada.)";
//       default:
//         return "Ocorreu um erro desconhecido. Tente novamente.";
//     }
//   }
// }
