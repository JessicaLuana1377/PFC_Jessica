import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants/experiment_types.dart';
import 'package:pfc_app/core/settings/constants/routes.dart';
import 'package:pfc_app/core/settings/constants/sql_constants.dart';
import 'package:pfc_app/features/database/db_manipulator.dart';
import 'package:pfc_app/features/home/data/reader_model.dart';
import 'package:pfc_app/features/reader/data/exp_model.dart';
import 'package:pfc_app/navigation/navigator_service.dart';
import 'package:uuid/uuid.dart';

class ReaderHPViewModel extends ChangeNotifier {
  late ReaderModel me; // TODO: fazer deste um value notifier
  final DBManipulator _db;
  final NavigatorService navigator;

  ReaderHPViewModel(this._db, this.navigator) {
    fetchDataFromDatabase();
  }

  bool init() {
    if (me == null) {
      return false;
    } else {
      // _db.addListener(onDbNotifier);
      return true;
    }
  }

  final TextEditingController controller = TextEditingController();

  @override
  void dispose() {
    log("Destrutor ReaderViewModel");
    // _db.removeListener(onDbNotifier);
    super.dispose();
  }

  // void onDbNotifier() {
  //   log("onDbNotifier");
  //   experiments.clear();
  //   fetchDataFromDatabase();
  // }

  List<ExpModel> experiments = [];
  ReaderModel get project => me;

  Future<void> fetchDataFromDatabase() async {
    final List<Map<String, dynamic>>? maps = await _db.getExperimentOfProject(
      me.id,
    );
    if (maps == null) return;

    experiments = maps.map((map) => ExpModel.fromMap(map)).toList();
    notifyListeners();
  }

  // void updateDataWithCloud() {}
  // void saveDataToCloud() {}
  // void removeDataFromCloud() {}

  Future<void> removeExpFromDatabase(ExpModel exp) async {
    await _db.removeExperiment(exp.id);
    fetchDataFromDatabase();
  }

  void goTo(BuildContext context, ExpModel exp) {
    // TODO: corrigir a navegação
    if (exp.type == readerTypes[1] || exp.type == "Calibração") {
      //TODO: remover o calibração
      navigator.navigateToPushNamedWithArgs(routeCalHomePage, exp);
    } else {
      navigator.navigateToPushNamedWithArgs(routeReaderHomePage, exp);
    }
  }

  Future<void> addNewExperiment() async {
    String? type = await navigator.showAddProjectPopUp(controller, readerTypes);
    if (type == null) return;
    String id = const Uuid().v1();

    ExpModel temp = ExpModel(
      id: id,
      name: controller.text,
      type: type,
      createdOn: DateTime.now(),
      projectId: me.id,
    );

    controller.clear();

    await _db.insertData(expTable, temp.toMap());
    fetchDataFromDatabase();
  }
}
