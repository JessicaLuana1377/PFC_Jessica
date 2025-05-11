import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/core/settings/constants/buttons.dart';
import 'package:pfc_app/core/utils/show_pop_up.dart';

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

  void navigateToPushNamedWithArgs(String routeName, dynamic args) {
    navigatorKey.currentState?.pushNamed(routeName, arguments: args);
  }

  void navigateToPushReplacementNamedWithArgs(String routeName, dynamic args) {
    navigatorKey.currentState?.pushReplacementNamed(routeName, arguments: args);
  }

  // Retornar para a tela anterior
  void goBack() {
    navigatorKey.currentState?.pop();
  }

  Future<void> showErrorPopUp(String msg, String title) async {
    await popUp.error(navigatorKey.currentState!.overlay!.context, msg, title);
  }

  Future<bool> showWarningPopUp(
    String msg,
    String title, {
    String firstButton = okButton,
  }) async {
    bool? result = await popUp.warning(
      navigatorKey.currentState!.overlay!.context,
      msg,
      title,
      firstButton: firstButton,
    );
    log(result.toString(), name: "Navigator");
    return result;
  }

  Future<String?> showAddProjectPopUp(
    TextEditingController controller,
    List<String> types,
  ) async {
    String? type = await popUp.addProject(
      context: navigatorKey.currentState!.overlay!.context,
      controller: controller,
      types: types,
    );

    return type;
  }

  Future<String?> showDownloadProjectPopUp(
    TextEditingController controller,
  ) async {
    String? projectId = await popUp.downloadProject(
      context: navigatorKey.currentState!.overlay!.context,
      controller: controller,
    );

    return projectId;
  }

  void snackMessage(String msg) {
    //TODO: usar
    ScaffoldMessenger.of(
      navigatorKey.currentState!.overlay!.context,
    ).showSnackBar(SnackBar(content: Text(msg)));
  }
}
