import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:pfc_app/navigation/navigator_service.dart';
import 'package:pfc_app/core/settings/constants.dart';
import 'package:pfc_app/core/utils/command.dart';
import 'package:pfc_app/core/utils/result.dart';
import 'package:pfc_app/features/auth/data/repository_impl.dart';
import 'package:pfc_app/features/auth/domain/user_entity.dart';
import 'package:pfc_app/features/auth/domain/auth_status.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepositoryImpl _auth;
  final NavigatorService _navigator;

  late AuthStatus status;
  bool showErrorPopUp = false;
  String msg = "";
  String title = "Erro";
  late final Command0<void, String> logInWithGoogleCommand;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  late final StreamSubscription _subscription;

  AuthViewModel(this._auth, this._navigator) {
    log("construtor", name: "AuthViewModel");
    status = _auth.status;
    _subscription = _auth.authStatusStream.listen((data) {
      log("authStatusStream", name: "AuthViewModel");
      status = data;
      notifyListeners();
    });
    logInWithGoogleCommand = Command0(_logInWithGoogle);
  }

  TextEditingController get name => _nameController;
  TextEditingController get email => _emailController;
  TextEditingController get password => _passwordController;

  void popUpOkAction() {
    // TODO: arrumar um jeito de tirar, pelo menos, o showpopup
    log("popUpOkAction", name: "AuthViewModel");
    _navigator.goBack();
    showErrorPopUp = false;
    msg = "";
    title = "Erro";
  }

  void navigateWithReplacement(String routeName) {
    log("navigateWithReplacement", name: "AuthViewModel");
    _navigator.navigateToPushReplacementNamed(routeName);
  }

  void navigate(String routeName) {
    log("navigate", name: "AuthViewModel");
    _navigator.navigateToPushNamed(routeName);
  }

  void navigateGoBack() {
    log("navigateGoBack", name: "AuthViewModel");
    _navigator.goBack();
  }

  void createAccount() async {
    log("createAccount", name: "AuthViewModel");
    Result<UserEntity, String> result =
        await _auth.createUserWithEmailAndPassword(
      _nameController.text,
      _emailController.text,
      _passwordController.text,
    );

    _nameController.clear();
    _emailController.clear();
    _passwordController.clear();

    checkFailure(result);
    if (result is Failure) return;
    sendVerificationEmail();
    _auth.isEmailVerified(time: 5);
    navigateWithReplacement(routeWrapper);
  }

  void deleteCurrentAccount() async {
    log("deleteCurrentAccount", name: "AuthViewModel");
    Result<void, String> result = await _auth.deleteCurrentUserAccount();

    checkFailure(result);
    if (result is! Failure) {
      _navigator.navigateToPushReplacementNamed(routeWrapper);
    }
  }

  void logInWithEmailAndPassword() async {
    log("logInWithEmailAndPassword", name: "AuthViewModel");
    Result<UserEntity, String> result = await _auth.logInWithEmailAndPassword(
        _emailController.text, _passwordController.text);

    _emailController.clear();
    _passwordController.clear();

    checkFailure(result);
  }

  Future<Result<void, String>> _logInWithGoogle() async {
    log("_logInWithGoogle", name: "AuthViewModel");
    Result<UserEntity, String> result = await _auth.logInWithGoogle();
    if (result is Failure && result.getFailureOrNull() == "Canceled") {
      return VoidSuccess();
    }
    checkFailure(result);
    if (result is Failure) {
      return Failure(result.getFailureOrNull()!);
    }
    return VoidSuccess();
  }

  void logOut() async {
    log("logOut", name: "AuthViewModel");
    Result<void, String> result = await _auth.logOut();
    checkFailure(result);
    if (result is! Failure) {
      _navigator.navigateToPushReplacementNamed(routeWrapper);
    }
  }

  void sendVerificationEmail() async {
    log("sendVerificationEmail", name: "AuthViewModel");
    Result<void, String> result = await _auth.sendEmailVerificationLink();
    checkFailure(result);
  }

  void sendPasswordResetEmail() async {
    log("SendPasswordResetEmail", name: "AuthViewModel");
    Result<void, String> result =
        await _auth.sendPasswordResetLink(_emailController.text);
    checkFailure(result);
  }

  @override
  void dispose() {
    log("dispose", name: "AuthViewModel");
    super.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _subscription.cancel();
  }

  void checkFailure(Result result) {
    log("checkFailure", name: "AuthViewModel");
    if (showErrorPopUp == true) {
      return;
    }
    if (result is Failure) {
      msg = result.getFailureOrNull()!;
      title = "Erro";
      showErrorPopUp = true;
      _navigator.showErrorPopUp(msg, title, popUpOkAction);
    }
  }

  void showSnackMessage(BuildContext context, String msg) {
    // TODO: adicionar isso na parte de enviar email para restaurar senha
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        // Text(""),
      ),
    );
  }
}
