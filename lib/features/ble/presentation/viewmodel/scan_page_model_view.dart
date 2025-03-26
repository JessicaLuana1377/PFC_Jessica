import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants/messages.dart';
import 'package:pfc_app/features/ble/data/ble_handler.dart';
import 'package:pfc_app/navigation/navigator_service.dart';

class ScanPageModelView extends ChangeNotifier {
  final BleHandler bleHandler;
  final NavigatorService navigator;

  ScanPageModelView(this.bleHandler, this.navigator);

  bool scanning = false;

  String get deviceConnected =>
      bleHandler.deviceConnected?.id ?? "No device connected";

  Future<void> error(String msg) async {
    await navigator.showErrorPopUp(msg, titleError);
  }

  void connectToDevice(String id) async {
    bool result = await bleHandler.connectToDevice(id);
    if (result) {
      notifyListeners();
    }
  }
}
