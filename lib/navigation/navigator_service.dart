import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';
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

  // Retornar para a tela anterior
  void goBack() {
    navigatorKey.currentState?.pop();
  }

  void showPopUp(String msg, String title, Function() action) {
    popUp.showPopup(
        navigatorKey.currentState!.overlay!.context, msg, title, action);
  }
}
