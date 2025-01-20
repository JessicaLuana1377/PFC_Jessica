import 'dart:async';
import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:pfc_app/core/settings/constants.dart';
import 'package:pfc_app/features/auth/data/user_model.dart';
import 'package:pfc_app/features/auth/domain/user_entity.dart';
import 'package:pfc_app/features/auth/tools.dart';

import '../../../core/utils/result.dart';
import '../domain/repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _auth;
  // final GoogleSignIn _googleSignIn;
  // final GoogleAuthProvider _googleAuthProvider;

  // AuthRepositoryImpl(this._auth, this._googleSignIn, this._googleAuthProvider) {
  AuthRepositoryImpl(this._auth) {
    _auth.setLanguageCode('pt');
    final user = convertUser(_auth.currentUser);
    refreshAuthStatus(user);
    _auth.userChanges().listen((data) {
      log("userChanges()", name: "Repository");
      final user = convertUser(_auth.currentUser);
      refreshAuthStatus(user);
    });
  }

  late AuthStatus status;
  final StreamController<AuthStatus> _controller =
      StreamController<AuthStatus>();

  @override
  Future<Result<UserEntity, String>> createUserWithEmailAndPassword(
      String name, String email, String password) async {
    log("createUserWithEmailAndPassword()", name: "Repository");
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      return Failure(_getErrorMessage(msgErrorEmptyFields));
    }
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      if (cred.user != null) {
        cred.user!.updateDisplayName(name);
        return Success(UserModel.fromFirebase(cred.user!));
      }
      return Failure(msgError);
    } on FirebaseAuthException catch (e) {
      return Failure(_getErrorMessage(e.code));
    } catch (e) {
      log(e.toString());
      return Failure(msgError);
    }
  }

  @override
  Future<Result<void, String>> deleteCurrentUserAccount() async {
    log("deleteCurrentUserAccount()", name: "Repository");
    try {
      // await FirebaseAuth.instance.currentUser!.delete();
      await _auth.currentUser!.delete();
      return VoidSuccess();
    } catch (e) {
      log(e.toString());
      return Failure(msgError);
    }
  }

  @override
  Future<Result<UserEntity, String>> logInWithEmailAndPassword(
      String email, String password) async {
    log("logInWithEmailAndPassword()", name: "Repository");
    if (email.isEmpty || password.isEmpty) {
      return Failure(_getErrorMessage(msgErrorEmptyFields));
    }
    try {
      final cred = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      if (cred.user != null) {
        return Success(UserModel.fromFirebase(cred.user!));
      }
      return Failure(msgError);
    } on FirebaseAuthException catch (e) {
      return Failure(_getErrorMessage(e.code));
    } catch (e) {
      log(e.toString());
      return Failure(msgError);
    }
  }

  @override
  Future<Result<UserEntity, String>> logInWithGoogle() async {
    log("logInWithGoogle", name: "Repository");
    try {
      final googleUser = await GoogleSignIn().signIn();
      // final googleUser = await _googleSignIn.signIn();
      final googleAuth = await googleUser?.authentication;

      final cred = GoogleAuthProvider.credential(
        // final cred = _googleAuthProvider.credential(
        idToken: googleAuth?.idToken,
        accessToken: googleAuth?.accessToken,
      );

      final userCred = await _auth.signInWithCredential(cred);

      if (userCred.user != null) {
        return Success(UserModel.fromFirebase(userCred.user!));
      }
      return Failure(msgError);
    } on FirebaseAuthException catch (e) {
      return Failure(_getErrorMessage(e.code));
    } catch (e) {
      log(e.toString());
      return Failure(msgError);
    }
  }

  @override
  Future<Result<void, String>> logOut() async {
    log("logOut()", name: "Repository");
    try {
      await _auth.signOut();
      return VoidSuccess();
    } catch (e) {
      log(e.toString());
      return Failure(msgError);
    }
  }

  @override
  Future<Result<void, String>> sendEmailVerificationLink() async {
    log("sendEmailVerificationLink()", name: "Repository");
    try {
      await _auth.currentUser?.sendEmailVerification();
      return VoidSuccess();
    } on FirebaseAuthException catch (e) {
      return Failure(_getErrorMessage(e.code));
    } catch (e) {
      log(e.toString());
      return Failure(msgError);
    }
  }

  Future<void> isEmailVerified() async {
    log("isEmailVerified()", name: "Repository");
    Timer.periodic(
      const Duration(seconds: 5),
      (timer) {
        log("timer", name: "Repository");
        // FirebaseAuth.instance.currentUser?.reload();
        // if (FirebaseAuth.instance.currentUser!.emailVerified == true) {
        //   timer.cancel();
        //   final user = convertUser(FirebaseAuth.instance.currentUser);
        //   refreshAuthStatus(user);
        // }
        _auth.currentUser?.reload();
        if (_auth.currentUser!.emailVerified == true) {
          timer.cancel();
          final user = convertUser(_auth.currentUser);
          refreshAuthStatus(user);
        }
      },
    );
  }

  @override
  Future<Result<void, String>> sendPasswordResetLink(String email) async {
    log("sendPasswordResetLink()", name: "Repository");
    if (email.isEmpty) {
      return Failure(_getErrorMessage(msgErrorEmptyFields));
    }
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return VoidSuccess();
    } on FirebaseAuthException catch (e) {
      return Failure(_getSendPasswordEmailErrorMessage(e.code));
    } catch (e) {
      log(e.toString());
      return Failure(msgError);
    }
  }

  @override
  UserEntity? get user => UserModel.fromFirebase(_auth.currentUser!);

  String _getErrorMessage(String message) {
    switch (message) {
      case "email-already-in-use":
        return "Este e-mail já está em uso.";
      case "invalid-email":
        return "O endereço de e-mail informado é inválido.";
      case "operation-not-allowed":
        return "A conta não está habilitada.";
      case "weak-password":
        return "A senha informada é muito fraca. Sua senha deve ter pelo menos 6 caracteres";
      case "too-many-requests":
        return "Você realizou muitas tentativas em um curto período. Aguarde um momento antes de tentar novamente.";
      case "user-token-expired":
        return "Sua sessão expirou. Faça login novamente para continuar.";
      case "network-request-failed":
        return "Falha na solicitação de rede. Verifique sua conexão com a internet e tente novamente.";
      case "account-exists-with-different-credential":
        return "Já existe uma conta associada a este e-mail com credenciais diferentes.";
      case "invalid-credential":
        return "As credenciais fornecidas são inválidas ou expiraram.";
      case "INVALID_LOGIN_CREDENTIALS":
        return "As credenciais fornecidas são inválidas ou expiraram.";
      case "user-disabled":
        return "O usuário correspondente a estas credenciais foi desativado.";
      case "user-not-found":
        return "Nenhum usuário encontrado com o e-mail informado.";
      case "wrong-password":
        return "A senha fornecida está incorreta ou a conta não possui uma senha configurada.";
      case "invalid-verification-code":
        return "O código de verificação fornecido é inválido.";
      case "invalid-verification-id":
        return "O ID de verificação fornecido é inválido.";
      case "empty-field":
        return "Preencha todos os campos.";
      default:
        return "Ocorreu um erro desconhecido. Tente novamente.";
    }
  }

  String _getSendPasswordEmailErrorMessage(String message) {
    switch (message) {
      case "auth/invalid-email":
        return "O endereço de e-mail informado é inválido.";
      case "auth/missing-android-pkg-name":
        return "É necessário fornecer o nome do pacote Android se o aplicativo Android for necessário para ser instalado.";
      case "auth/missing-continue-uri":
        return "É necessário fornecer uma URL de continuação para prosseguir.";
      case "auth/missing-ios-bundle-id":
        return "É necessário fornecer o ID do pacote iOS se um ID da App Store for fornecido.";
      case "auth/invalid-continue-uri":
        return "A URL de continuação fornecida é inválida.";
      case "auth/unauthorized-continue-uri":
        return "O domínio da URL de continuação não está na lista de permissões. Adicione o domínio à lista de permissões no Console do Firebase.";
      case "auth/user-not-found":
        return "Nenhum usuário encontrado com o e-mail informado. (Esta exceção não é mais lançada quando a proteção contra enumeração de e-mail está habilitada.)";
      default:
        return "Ocorreu um erro desconhecido. Tente novamente.";
    }
  }

  UserModel? convertUser(User? user) {
    log("convertUser()", name: "Repository");
    return user == null ? null : UserModel.fromFirebase(user);
  }

  @override
  void refreshAuthStatus(UserEntity? data) {
    log("refreshAuthStatus()", name: "Repository");
    if (data == null) {
      status = AuthStatus.disconnected;
    } else {
      if (data.emailVerified == false) {
        status = AuthStatus.connectedUnverified;
      } else {
        status = AuthStatus.connectedVerified;
      }
    }
    log(status.toString(), name: "Repository");

    _controller.add(status);
  }

  @override
  Stream<AuthStatus> get authStatusStream => _controller.stream;
}
