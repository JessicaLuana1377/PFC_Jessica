import 'package:flutter/material.dart';
import 'package:pfc_app/navigation/navigator_service.dart';
import 'package:pfc_app/temporario/classTypes/calibrationType.dart';
import 'package:pfc_app/temporario/classTypes/modelTypes.dart';

class HomePageViewModel extends ChangeNotifier {
  // essa lista deve estender um valueNotifier para atualizar automaticamente a homepage
  final List<ModelTypes> classList = [CalibrationType("Calibração", "Exemplo")];
  final _navigator = NavigatorService();

  void add(String type, String name) {
    classList.add(CalibrationType(type, name));
    notifyListeners();
  }

  void navigationPop() {
    _navigator.goBack();
  }

  void navigation(String route) {
    _navigator.navigateToPushReplacementNamed(route);
  }
}
