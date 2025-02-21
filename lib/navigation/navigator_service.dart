import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/core/settings/constants.dart';
import 'package:pfc_app/core/utils/show_pop_up.dart';
import 'package:pfc_app/features/home/domain/projects_entity.dart';

class NavigatorService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  final PopUp popUp = GetIt.I<PopUp>();

  // Navegar para uma nova tela
  void navigateToPushNamed(String routeName) {
    navigatorKey.currentState?.pushNamed(routeName);
  }

  void navigateToPushReplacementNamed(String routeName) {
    navigatorKey.currentState?.pushReplacementNamed(routeName);
  }

  // Retornar para a tela anterior
  void goBack() {
    navigatorKey.currentState?.pop();
  }

  void showErrorPopUp(String msg, String title) {
    popUp.error(
      navigatorKey.currentState!.overlay!.context,
      msg,
      title,
    );
  }

  Future<bool> showWarningPopUp(String msg, String title,
      {String firstButton = okButton}) async {
    bool? result = await popUp.warning(
        navigatorKey.currentState!.overlay!.context, msg, title,
        firstButton: firstButton);
    log(result.toString(), name: "Navigator");
    return result;
  }

  void showAddProjectPopUp(TextEditingController controller, String id,
      Function(ProjectsEntity) action) {
    popUp.addProject(
      context: navigatorKey.currentState!.overlay!.context,
      controller: controller,
      action: action,
      id: id,
    );
  }

  void snackMessage(String msg) {
    ScaffoldMessenger.of(navigatorKey.currentState!.overlay!.context)
        .showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }
}
