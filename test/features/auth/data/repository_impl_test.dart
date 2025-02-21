// import 'dart:async';
// import 'dart:math';
//
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:get_it/get_it.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:mockito/mockito.dart';
// import 'package:pfc_app/core/settings/constants.dart';
// import 'package:pfc_app/core/utils/result.dart';
// import 'package:pfc_app/features/auth/dede/repository_impl.dart';
//
// import '../../../di/injector_test.dart';
// import '../../../di/injector_test.mocks.dart';
//
// const String msgEmptyField = "Preencha todos os campos.";
// const String msgUnkownError = "Ocorreu um erro desconhecido. Tente novamente.";
//
// final authCredential = MockAuthCredential();
//
// class MockCredentialProvider extends Mock {
//   AuthCredential call({String? idToken, String? accessToken}) {
//     return authCredential;
//   }
// }
//
// class MockAuthCredential extends Mock implements AuthCredential {}
//
// void main() {
//   setupMock();
//   final auth = GetIt.I<FirebaseAuth>();
//   final google = GetIt.I<GoogleSignIn>();
//   final googleAccount = GetIt.I<GoogleSignInAccount>();
//   final googleAuth = GetIt.I<GoogleSignInAuthentication>();
//
//   final credProvider = MockCredentialProvider();
//
//   when(auth.currentUser).thenReturn(null);
//   when(auth.userChanges()).thenAnswer((_) => Stream<User?>.value(MockUser()));
//
//   final repo = AuthRepositoryImpl(auth, google, credProvider);
//
//   group("Testes unitarios para criação de um usuario", () {
//     test("Cria um usuario com sucesso", () async {
//       when(auth.createUserWithEmailAndPassword(
//               email: "email", password: "password"))
//           .thenAnswer((_) async {
//         final user = MockUser();
//
//         when(user.updateDisplayName("name"))
//             .thenAnswer((_) async => Future.value());
//
//         when(user.uid).thenAnswer((_) => "uid");
//         when(user.displayName).thenAnswer((_) => null);
//         when(user.email).thenAnswer((_) => null);
//         when(user.emailVerified).thenAnswer((_) => true);
//         when(user.photoURL).thenAnswer((_) => null);
//
//         MockUserCredential cred = MockUserCredential();
//         when(cred.user).thenAnswer((_) => user);
//         return cred;
//       });
//       final result = await repo.createUserWithEmailAndPassword(
//           "name", "email", "password");
//
//       expect(result is Success, true);
//     });
//
//     test("Erro: algum campo em branco", () async {
//       final result =
//           await repo.createUserWithEmailAndPassword("", "email", "password");
//
//       expect(result is Failure, true);
//       expect(result.getFailureOrNull(), "Preencha todos os campos.");
//     });
//
//     test("Erro: retorno cred.user = null", () async {
//       when(auth.createUserWithEmailAndPassword(
//               email: "email", password: "password"))
//           .thenAnswer((_) async {
//         MockUserCredential cred = MockUserCredential();
//         when(cred.user).thenAnswer((_) => null);
//         return cred;
//       });
//       final result = await repo.createUserWithEmailAndPassword(
//           "name", "email", "password");
//
//       expect(result is Failure, true);
//       expect(result.getFailureOrNull(), msgError);
//     });
//
//     test("Erro: FirebaseAuthException", () async {
//       when(auth.createUserWithEmailAndPassword(
//               email: "email", password: "password"))
//           .thenThrow(FirebaseAuthException(code: "teste"));
//       final result = await repo.createUserWithEmailAndPassword(
//           "name", "email", "password");
//
//       expect(result is Failure, true);
//       expect(result.getFailureOrNull(), msgUnkownError);
//     });
//
//     test("Erro: Exception", () async {
//       when(auth.createUserWithEmailAndPassword(
//               email: "email", password: "password"))
//           .thenThrow(Exception(["teste"]));
//       final result = await repo.createUserWithEmailAndPassword(
//           "name", "email", "password");
//
//       expect(result is Failure, true);
//       expect(result.getFailureOrNull(), msgError);
//     });
//   });
//
//   group("Testes unitários para deletar o usuario conectado", () {
//     test("Sucesso ao deletar usuário", () async {
//       final user = MockUser();
//       when(user.delete()).thenAnswer((_) => Future.value());
//       when(auth.currentUser).thenAnswer((_) => user);
//
//       final result = await repo.deleteCurrentUserAccount();
//
//       expect(result is VoidSuccess, true);
//     });
//
//     test("Erro ao deletar usuário", () async {
//       final user = MockUser();
//       when(user.delete()).thenThrow(Exception("erro"));
//       when(auth.currentUser).thenAnswer((_) => user);
//
//       final result = await repo.deleteCurrentUserAccount();
//
//       expect(result is Failure, true);
//     });
//   });
//
//   group("Testes unitário para login com email e senha", () {
//     test("Sucesso em logar usuário", () async {
//       when(auth.signInWithEmailAndPassword(
//               email: "email", password: "password"))
//           .thenAnswer((_) async {
//         final user = MockUser();
//
//         when(user.updateDisplayName("name"))
//             .thenAnswer((_) async => Future.value());
//
//         when(user.uid).thenAnswer((_) => "uid");
//         when(user.displayName).thenAnswer((_) => null);
//         when(user.email).thenAnswer((_) => null);
//         when(user.emailVerified).thenAnswer((_) => true);
//         when(user.photoURL).thenAnswer((_) => null);
//
//         MockUserCredential cred = MockUserCredential();
//         when(cred.user).thenAnswer((_) => user);
//         return cred;
//       });
//
//       final result = await repo.logInWithEmailAndPassword("email", "password");
//
//       expect(result is Success, true);
//     });
//
//     test("Erro: algum campo em branco", () async {
//       final result = await repo.logInWithEmailAndPassword("", "password");
//
//       expect(result is Failure, true);
//       expect(result.getFailureOrNull(), msgEmptyField);
//     });
//
//     test("Erro: retorno cred.user = null", () async {
//       when(auth.signInWithEmailAndPassword(
//               email: "email", password: "password"))
//           .thenAnswer((_) async {
//         MockUserCredential cred = MockUserCredential();
//         when(cred.user).thenAnswer((_) => null);
//         return cred;
//       });
//
//       final result = await repo.logInWithEmailAndPassword("email", "password");
//
//       expect(result is Failure, true);
//       expect(result.getFailureOrNull(), msgError);
//     });
//
//     test("Erro: FirebaseAuthException", () async {
//       when(auth.signInWithEmailAndPassword(
//               email: "email", password: "password"))
//           .thenThrow(FirebaseAuthException(code: "teste"));
//
//       final result = await repo.logInWithEmailAndPassword("email", "password");
//
//       expect(result is Failure, true);
//       expect(result.getFailureOrNull(), msgUnkownError);
//     });
//
//     test("Erro: Exception", () async {
//       when(auth.signInWithEmailAndPassword(
//               email: "email", password: "password"))
//           .thenThrow(Exception("teste"));
//
//       final result = await repo.logInWithEmailAndPassword("email", "password");
//
//       expect(result is Failure, true);
//       expect(result.getFailureOrNull(), msgError);
//     });
//   });
//
//   group("Testes unitário para login com google", () {
//     test("Login realizado com sucesso", () async {
//       final user = MockUser();
//       final MockUserCredential cred = MockUserCredential();
//
//       when(user.uid).thenAnswer((_) => "uid");
//       when(user.displayName).thenAnswer((_) => null);
//       when(user.email).thenAnswer((_) => null);
//       when(user.emailVerified).thenAnswer((_) => true);
//       when(user.photoURL).thenAnswer((_) => null);
//
//       when(cred.user).thenAnswer((_) => user);
//
//       when(auth.signInWithCredential(authCredential))
//           .thenAnswer((_) async => cred);
//
//       when(googleAuth.idToken).thenReturn("idToken");
//       when(googleAuth.accessToken).thenReturn("accessToken");
//
//       when(googleAccount.authentication).thenAnswer((_) async => googleAuth);
//       when(google.signIn()).thenAnswer((_) async => googleAccount);
//
//       final result = await repo.logInWithGoogle();
//
//       expect(result is Success, true);
//     });
//
//     test("Erro: retorno cred.user = null", () async {
//       final MockUserCredential cred = MockUserCredential();
//
//       when(cred.user).thenAnswer((_) => null);
//
//       when(auth.signInWithCredential(authCredential))
//           .thenAnswer((_) async => cred);
//
//       when(googleAuth.idToken).thenReturn("idToken");
//       when(googleAuth.accessToken).thenReturn("accessToken");
//
//       when(googleAccount.authentication).thenAnswer((_) async => googleAuth);
//       when(google.signIn()).thenAnswer((_) async => googleAccount);
//
//       final result = await repo.logInWithGoogle();
//
//       expect(result is Failure, true);
//       expect(result.getFailureOrNull(), msgError);
//     });
//
//     test("Erro: FirebaseAuthException", () async {
//       when(auth.signInWithCredential(authCredential))
//           .thenThrow(FirebaseAuthException(code: "teste"));
//
//       when(googleAuth.idToken).thenReturn("idToken");
//       when(googleAuth.accessToken).thenReturn("accessToken");
//
//       when(googleAccount.authentication).thenAnswer((_) async => googleAuth);
//       when(google.signIn()).thenAnswer((_) async => googleAccount);
//
//       final result = await repo.logInWithGoogle();
//
//       expect(result is Failure, true);
//       expect(result.getFailureOrNull(), msgUnkownError);
//     });
//
//     test("Erro: Exception", () async {
//       when(auth.signInWithCredential(authCredential))
//           .thenThrow(FirebaseAuthException(code: "teste"));
//
//       when(googleAuth.idToken).thenReturn("idToken");
//       when(googleAuth.accessToken).thenReturn("accessToken");
//
//       when(googleAccount.authentication).thenAnswer((_) async => googleAuth);
//       when(google.signIn()).thenAnswer((_) async => googleAccount);
//
//       final result = await repo.logInWithGoogle();
//
//       expect(result is Failure, true);
//       expect(result.getFailureOrNull(), msgUnkownError);
//     });
//   });
//
//   group("Testes unitários para logout", () {
//     test("Logout com sucesso", () async {
//       when(auth.signOut()).thenAnswer((_) async => Future.value());
//       final result = await repo.logOut();
//       expect(result is VoidSuccess, true);
//     });
//
//     test("Erro ao realizar logout", () async {
//       when(auth.signOut()).thenThrow(Exception("teste"));
//       final result = await repo.logOut();
//       expect(result is Failure, true);
//     });
//   });
//
//   group("Testes unitários para enviar email de verificação", () {
//     test("Enviando o email com sucesso", () async {
//       final user = MockUser();
//       when(user.sendEmailVerification())
//           .thenAnswer((_) async => Future.value());
//
//       when(auth.currentUser).thenAnswer((_) => user);
//
//       final result = await repo.sendEmailVerificationLink();
//       expect(result is VoidSuccess, true);
//     });
//
//     test("Erro: FirebaseAuthException", () async {
//       when(auth.currentUser).thenThrow(FirebaseAuthException(code: "teste"));
//
//       final result = await repo.sendEmailVerificationLink();
//       expect(result is Failure, true);
//       expect(result.getFailureOrNull(), msgUnkownError);
//     });
//
//     test("Erro: Exception", () async {
//       when(auth.currentUser).thenThrow(Exception("teste"));
//
//       final result = await repo.sendEmailVerificationLink();
//       expect(result is Failure, true);
//       expect(result.getFailureOrNull(), msgError);
//     });
//   });
//
//   group("Testes unitários para verificação de usuário (isVerified)", () {
//     test("Função realiza varias tentativas de verificação", () async {
//       final user = MockUser();
//       int count = 0;
//
//       when(user.uid).thenAnswer((_) => "uid");
//       when(user.displayName).thenAnswer((_) => null);
//       when(user.email).thenAnswer((_) => null);
//       when(user.emailVerified).thenAnswer((_) => true);
//       when(user.photoURL).thenAnswer((_) => null);
//
//       when(user.reload()).thenAnswer((_) async {
//         count++;
//         return Future.value();
//       });
//
//       when(user.emailVerified).thenReturn(false);
//
//       Timer(const Duration(seconds: 5), () {
//         when(user.emailVerified).thenReturn(true);
//       });
//
//       when(auth.currentUser).thenReturn(user);
//
//       await repo.isEmailVerified(time: 1);
//
//       await Future.delayed(const Duration(seconds: 8));
//       expect(count, 5);
//     });
//   });
//
//   // group(description, body)
// }
