import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:pfc_app/features/auth/data/repository_impl.dart';
import 'package:pfc_app/features/auth/domain/user_entity.dart';
import 'package:pfc_app/features/home/domain/classes_entity.dart';
import 'package:pfc_app/navigation/navigator_service.dart';

class HomePageViewModel extends ChangeNotifier {
  final AuthRepositoryImpl auth;
  final NavigatorService _navigator;

  final List<ClassesEntity> localClassList = [];
  final List<ClassesEntity> remoteClassList = [];

  UserEntity get currentUser => ;

  HomePageViewModel(this.auth, this._navigator);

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
}
