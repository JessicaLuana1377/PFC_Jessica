import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:pfc_app/core/settings/constants.dart';
import 'package:pfc_app/core/utils/result.dart';
import 'package:pfc_app/features/auth/data/repository_impl.dart';

import '../../../di/injector_test.dart';
import '../../../di/injector_test.mocks.dart';

const String msgEmptyField = "Preencha todos os campos.";
const String msgUnkownError = "Ocorreu um erro desconhecido. Tente novamente.";

void main() {
  setupMock();
  final _auth = GetIt.I<FirebaseAuth>();
  when(_auth.currentUser).thenReturn(null);
  when(_auth.userChanges()).thenAnswer((_) => Stream<User?>.value(MockUser()));
  final repo = AuthRepositoryImpl(_auth);

  group("Testes unitarios para criação de um usuario", () {
    test("Cria um usuario com sucesso", () async {
      when(_auth.createUserWithEmailAndPassword(
              email: "email", password: "password"))
          .thenAnswer((_) async {
        final user = MockUser();

        when(user.updateDisplayName("name"))
            .thenAnswer((_) async => Future.value());

        when(user.uid).thenAnswer((_) => "uid");
        when(user.displayName).thenAnswer((_) => null);
        when(user.email).thenAnswer((_) => null);
        when(user.emailVerified).thenAnswer((_) => true);
        when(user.photoURL).thenAnswer((_) => null);

        MockUserCredential cred = MockUserCredential();
        when(cred.user).thenAnswer((_) => user);
        return cred;
      });
      final result = await repo.createUserWithEmailAndPassword(
          "name", "email", "password");

      expect(result is Success, true);
    });

    test("Erro: algum campo em branco", () async {
      final result =
          await repo.createUserWithEmailAndPassword("", "email", "password");

      expect(result is Failure, true);
      expect(result.getFailureOrNull(), "Preencha todos os campos.");
    });

    test("Erro: retorno cred.user = null", () async {
      when(_auth.createUserWithEmailAndPassword(
              email: "email", password: "password"))
          .thenAnswer((_) async {
        MockUserCredential cred = MockUserCredential();
        when(cred.user).thenAnswer((_) => null);
        return cred;
      });
      final result = await repo.createUserWithEmailAndPassword(
          "name", "email", "password");

      expect(result is Failure, true);
      expect(result.getFailureOrNull(), msgError);
    });

    test("Erro: FirebaseAuthException", () async {
      when(_auth.createUserWithEmailAndPassword(
              email: "email", password: "password"))
          .thenThrow(FirebaseAuthException(code: "teste"));
      final result = await repo.createUserWithEmailAndPassword(
          "name", "email", "password");

      expect(result is Failure, true);
      expect(result.getFailureOrNull(), msgUnkownError);
    });

    test("Erro: Exception", () async {
      when(_auth.createUserWithEmailAndPassword(
              email: "email", password: "password"))
          .thenThrow(Exception(["teste"]));
      final result = await repo.createUserWithEmailAndPassword(
          "name", "email", "password");

      expect(result is Failure, true);
      expect(result.getFailureOrNull(), msgError);
    });
  });

  group("Testes unitários para deletar o usuario conectado", () {
    test("Sucesso ao deletar usuário", () async {
      final user = MockUser();
      when(user.delete()).thenAnswer((_) => Future.value());
      when(_auth.currentUser).thenAnswer((_) => user);

      final result = await repo.deleteCurrentUserAccount();

      expect(result is VoidSuccess, true);
    });

    test("Erro ao deletar usuário", () async {
      final user = MockUser();
      when(user.delete()).thenThrow(Exception("erro"));
      when(_auth.currentUser).thenAnswer((_) => user);

      final result = await repo.deleteCurrentUserAccount();

      expect(result is Failure, true);
    });
  });

  group("Testes unitário para login com email e senha", () {
    test("Sucesso em logar usuário", () async {
      when(_auth.signInWithEmailAndPassword(
              email: "email", password: "password"))
          .thenAnswer((_) async {
        final user = MockUser();

        when(user.updateDisplayName("name"))
            .thenAnswer((_) async => Future.value());

        when(user.uid).thenAnswer((_) => "uid");
        when(user.displayName).thenAnswer((_) => null);
        when(user.email).thenAnswer((_) => null);
        when(user.emailVerified).thenAnswer((_) => true);
        when(user.photoURL).thenAnswer((_) => null);

        MockUserCredential cred = MockUserCredential();
        when(cred.user).thenAnswer((_) => user);
        return cred;
      });

      final result = await repo.logInWithEmailAndPassword("email", "password");

      expect(result is Success, true);
    });

    test("Erro: algum campo em branco", () async {
      final result = await repo.logInWithEmailAndPassword("", "password");

      expect(result is Failure, true);
      expect(result.getFailureOrNull(), msgEmptyField);
    });

    test("Erro: retorno cred.user = null", () async {
      when(_auth.signInWithEmailAndPassword(
              email: "email", password: "password"))
          .thenAnswer((_) async {
        MockUserCredential cred = MockUserCredential();
        when(cred.user).thenAnswer((_) => null);
        return cred;
      });

      final result = await repo.logInWithEmailAndPassword("email", "password");

      expect(result is Failure, true);
      expect(result.getFailureOrNull(), msgError);
    });

    test("Erro: FirebaseAuthException", () async {
      when(_auth.signInWithEmailAndPassword(
              email: "email", password: "password"))
          .thenThrow(FirebaseAuthException(code: "teste"));

      final result = await repo.logInWithEmailAndPassword("email", "password");

      expect(result is Failure, true);
      expect(result.getFailureOrNull(), msgUnkownError);
    });

    test("Erro: Exception", () async {
      when(_auth.signInWithEmailAndPassword(
              email: "email", password: "password"))
          .thenThrow(Exception("teste"));

      final result = await repo.logInWithEmailAndPassword("email", "password");

      expect(result is Failure, true);
      expect(result.getFailureOrNull(), msgError);
    });
  });
}
