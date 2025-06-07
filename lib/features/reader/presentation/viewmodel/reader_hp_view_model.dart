import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants/experiment_types.dart';
import 'package:pfc_app/core/settings/constants/routes.dart';
import 'package:pfc_app/core/settings/constants/sql_constants.dart';
import 'package:pfc_app/features/cloud/data_sync_service.dart';
import 'package:pfc_app/features/database/db_manipulator.dart';
import 'package:pfc_app/features/home/data/reader_model.dart';
import 'package:pfc_app/features/reader/data/exp_model.dart';
import 'package:pfc_app/navigation/navigator_service.dart';
import 'package:pfc_app/navigation/reader_exps_args.dart';
import 'package:uuid/uuid.dart';

class ReaderHPViewModel extends ChangeNotifier {
  final ReaderModel me;
  final DBManipulator _db;
  final NavigatorService navigator;
  final DataSyncService dataSyncService;

  ReaderHPViewModel(
    this._db, {
    required this.navigator,
    required this.me,
    required this.dataSyncService,
  }) {
    fetchDataFromDatabase();
    _db.addListener(onDbNotifier);
  }

  final TextEditingController controller = TextEditingController();

  @override
  void dispose() {
    log("Destrutor ReaderViewModel");
    controller.dispose();
    _db.removeListener(onDbNotifier);
    super.dispose();
  }

  List<ExpModel> experiments = [];
  ReaderModel get project => me;

  void onDbNotifier() {
    fetchDataFromDatabase();
  }

  Future<void> fetchDataFromDatabase() async {
    experiments.clear();
    final List<Map<String, dynamic>>? maps = await _db.getExperimentOfProject(
      me.id,
    );
    if (maps == null) {
      notifyListeners();
      return;
    }

    experiments = maps.map((map) => ExpModel.fromMap(map)).toList();
    notifyListeners();
  }

  Future<void> removeExp(ExpModel exp) async {
    if (me.inCloud) {
      await dataSyncService.removeExp(exp.id);
    }
    await _db.removeExperiment(exp.id);
    fetchDataFromDatabase();
  }

  void goTo(BuildContext context, ExpModel exp) {
    dataSyncService.expId = exp.id;
    ReaderExpsArgs args = ReaderExpsArgs(exp, dataSyncService);
    if (exp.type == readerTypes[1]) {
      navigator.navigateToPushNamedWithArgs(routeCalHomePage, args);
    } else if (exp.type == readerTypes[0]) {
      navigator.navigateToPushNamedWithArgs(routeReaderHomePage, args);
    } else {
      navigator.navigateToPushNamedWithArgs(routeBufferHomePage, args);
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

    log("antes do if", name: "reader");
    if (me.inCloud) {
      log("entrou no if", name: "reader");
      await dataSyncService.addExp(id);
    }
    fetchDataFromDatabase();
  }
}
