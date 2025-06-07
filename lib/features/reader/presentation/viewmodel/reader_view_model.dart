import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/core/settings/constants/ble_constants.dart';
import 'package:pfc_app/core/settings/constants/calibration_constants.dart';
import 'package:pfc_app/core/settings/constants/experiment_types.dart';
import 'package:pfc_app/core/settings/constants/messages.dart';
import 'package:pfc_app/core/settings/constants/sql_constants.dart';
import 'package:pfc_app/core/utils/result.dart';
import 'package:pfc_app/features/ble/data/ble_handler.dart';
import 'package:pfc_app/features/calibration/calibration.dart';
import 'package:pfc_app/features/charts/calibration_cartesian_chart.dart';
import 'package:pfc_app/features/cloud/data_sync_service.dart';
import 'package:pfc_app/features/database/db_manipulator.dart';
import 'package:pfc_app/features/reader/data/calibration_parameters.dart';
import 'package:pfc_app/features/reader/data/dual_value_model.dart';
import 'package:pfc_app/features/reader/data/exp_model.dart';
import 'package:pfc_app/features/share/share.dart';
import 'package:pfc_app/navigation/navigator_service.dart';
import 'package:uuid/uuid.dart';

class ReaderViewModel extends ChangeNotifier {
  final CalibrationCartesianChart chart;
  final DBManipulator _db;
  final NavigatorService navigator;
  final ExpModel me;
  final ShareService share;
  final BleHandler bleHandler;
  final DataSyncService dataSyncService;

  ReaderViewModel(
    this.chart,
    this._db,
    this.navigator,
    this.share,
    this.bleHandler, {
    required this.me,
    required this.dataSyncService,
  }) {
    fetchDataFromDatabase();
  }

  @override
  void dispose() {
    super.dispose();
    xController.dispose();
    yController.dispose();
    taController.dispose();
  }

  bool isManual = true;
  bool addCalibration = false;
  bool showEditingFields = false;
  bool calibrationSelected = false;
  bool calibrarionSelectedIsExp = false;
  bool noCalibrationEquationInExp = false;
  double readValue = 0;
  TextEditingController xController = TextEditingController();
  TextEditingController yController = TextEditingController();
  TextEditingController taController = TextEditingController();

  final String _serviceUuid = "4fafc201-1fb5-459e-8fcc-c5c9c331914b";
  final String _characteristicUuid = "beb5483e-36e1-4688-b7f5-ea07361b26a8";

  late Timer readingPeriod;

  int? calibrationType; //TODO: arrumar isso aqui
  String? calibrationName;

  final List<ExpModel> existingCalibrations = [];
  final List<String> calibrationOptions = [];

  double get ta => chart.ta;

  void shareFile() {
    List<ValueModel> data = chart.chartData;
    share.shareFile(data, me);
  }

  Future<void> retry() async {
    chart.clear();

    final List<Map<String, dynamic>>? data = await _db.getData(me.id);
    if (data != null) {
      for (var item in data) {
        await dataSyncService.removeData(item[idCol]);
      }
    }

    await _db.removeAllDataFrom(expIdCol, me.id);
    if (chart.calibration.type == interCal) {
      doCalibration();
    }
    notifyListeners();
  }

  Future<void> dataUpdate(ValueModel item) async {
    await _db.updateData(dataTable, item.toMap());
    await dataSyncService.uptadeData(item.id);
  }

  Future<void> fetchDataFromDatabase() async {
    final List<Map<String, dynamic>>? data = await _db.getData(me.id);
    final Map<String, dynamic>? strings = await _db.getStringData(me.id);
    final Map<String, dynamic>? calibration = await _db.getCalibrationData(
      me.calibrationId,
    );
    final List<Map<String, dynamic>> calibrationExp = await _db.getExperiment(
      me.calibrationId,
    );

    if (me.calibrationId != "N/I") {
      addCalibration = true;
      calibrationSelected = true;
    }

    if (strings != null) {
      chart.title = strings[titleCol];
      chart.xlabel = strings[xLabelCol];
      chart.ylabel = strings[yLabelCol];
    }

    if (calibration != null) {
      chart.calibration.type = calibration[typeCol];
      chart.calibration.parameters.completeUpdate(
        double.parse(calibration[gainCol]),
        double.parse(calibration[biasCol]),
        double.parse(calibration[tauCol]),
        int.parse(calibration[windowLengthCol]),
      );
      chart.calibration.parameters.partialUpdate(
        newInput: double.parse(calibration[inputCol]),
        newInputTime: double.parse(calibration[inputTimeCol]),
      );

      if (calibration[idCol] != me.id) {
        calibrarionSelectedIsExp = true;
      }
      if (chart.calibration.type == interCal) {
        doCalibration();
      }
    }

    if (data != null) {
      List<ValueModel> dataConverted =
          data.map((map) => ValueModel.fromMap(map)).toList();
      chart.update(dataConverted);
    }

    if (calibrationExp.isNotEmpty) {
      calibrationName = calibrationExp[0]["name"];
    }

    notifyListeners();
  }

  Future<void> addDesiredTau(double tauD) async {
    CalibrationParameters parameters = chart.calibration.parameters;
    parameters.bias = tauD;
    await newParameters(parameters);
    doCalibration();
  }

  void fetchCalibrationDataFromDatabase() async {
    log("fetchCalibrationDataFromDatabasefetch", name: "RVM");
    calibrationOptions.clear();
    existingCalibrations.clear();
    final List<Map<String, dynamic>>? maps = await _db.getExperimentsOfType(
      me.projectId,
      readerTypes[1],
    );
    if (maps != null) {
      List<ExpModel> data = maps.map((map) => ExpModel.fromMap(map)).toList();

      for (int i = 0; i < data.length; i++) {
        existingCalibrations.add(data[i]);
        calibrationOptions.add(data[i].name);
      }
    }
    calibrationOptions.addAll(calibrationDefaultTypes);

    notifyListeners();
  }

  Future<void> updateNames(
    String title,
    String xLabel,
    String yLabel,
    String xUnit,
    String yUnit,
  ) async {
    me.xUnit = xUnit;
    me.yUnit = yUnit;

    Map<String, String> temp = {
      titleCol: title,
      xLabelCol: xLabel,
      yLabelCol: yLabel,
      idCol: me.id,
    };

    chart.title = title;
    chart.xlabel = xLabel;
    chart.ylabel = yLabel;

    notifyListeners();
    await _db.updateData(expTable, me.toMap());
    await _db.updateData(stringDataTable, temp);
    await dataSyncService.uptadeExp(xUnit: me.xUnit, yUnit: me.yUnit);
    await dataSyncService.updateStringData(me.id);
  }

  Future<void> newParameters(CalibrationParameters parameters) async {
    log("newParameters", name: "RVM");

    chart.calibration.parameters.completeUpdate(
      parameters.gain,
      parameters.bias,
      parameters.tau,
      parameters.windowLength,
    );

    Map<String, String> temp = {
      idCol: me.calibrationId,
      typeCol: chart.calibration.type,
      gainCol: chart.calibration.parameters.gain.toString(),
      biasCol: chart.calibration.parameters.bias.toString(),
      tauCol: chart.calibration.parameters.tau.toString(),
      windowLengthCol: chart.calibration.parameters.windowLength.toString(),
      inputCol: chart.calibration.parameters.input.toString(),
      inputTimeCol: chart.calibration.parameters.inputTime.toString(),
    };

    await _db.updateData(calibrationDataTable, temp);
    await dataSyncService.updateCalibrationData(me.calibrationId);

    doCalibration();
    notifyListeners();
  }

  void receivingSelectedCalibration(int value) {
    processingSelectedCalibration(value);
    calibrationType = value;
  }

  Future<void> processingSelectedCalibration(int value) async {
    int n = existingCalibrations.length;
    calibrationSelected = true;

    if (value < n) {
      me.calibrationId = existingCalibrations[value].id;

      Map<String, dynamic>? data = await _db.getCalibrationData(
        me.calibrationId,
      );

      if (data != null) {
        chart.calibration.type = data['type'];

        chart.calibration.parameters.completeUpdate(
          double.parse(data[gainCol]),
          double.parse(data[biasCol]),
          double.parse(data[tauCol]),
          int.parse(data[windowLengthCol]),
        );

        doCalibration();
      } else {
        noCalibrationEquationInExp = true;
      }

      calibrarionSelectedIsExp = true;
    } else {
      calibrarionSelectedIsExp = false;

      List<String> options = [movingAverageCal, linearCal, dynamicCal];
      chart.calibration.type = options[value - n];
      me.calibrationId = me.id;
    }

    await _db.updateData(expTable, me.toMap());
    await dataSyncService.uptadeExp(calibrationId: me.calibrationId);
    await dataSyncService.updateCalibrationData(me.calibrationId);
    notifyListeners();
  }

  Future<void> doCalibration() async {
    List<ValueModel> data = chart.chartData;
    chart.clear();

    if (chart.calibration.type == interCal) {
      final List<Map<String, dynamic>>? maps = await _db.getData(
        me.calibrationId,
      );
      if (maps == null) return;

      List<ValueModel> data =
          maps.map((map) => ValueModel.fromMap(map)).toList();

      for (int i = 0; i < data.length; i++) {
        chart.calibration.addPoint(
          point: data[i].yValue,
          standard: data[i].xValue,
        );
      }
    }

    bool isMA = chart.calibration.type == movingAverageCal;
    for (int i = 0; i < data.length; i++) {
      data[i].xValue =
          chart.calibration.applying(
            data[i].yValue - data[0].yValue,
            ta: chart.ta,
          ) +
          data[0].yValue;

      chart.addPoint(data[i], addInCalibration: isMA);
      dataUpdate(data[i]);
    }
  }

  Widget makeTable() {
    if (chart.chartData.isEmpty) {
      return const Center(child: Text("Nenhum dado."));
    }
    return DataTable(
      columnSpacing: 12.0,
      columns: [
        const DataColumn(label: Text("Horário", softWrap: true)),
        DataColumn(
          label: SizedBox(
            width: 70,
            child: Text(
              "Valor calibrado (${me.xUnit})",
              softWrap: true,
              maxLines: 3,
              overflow: TextOverflow.visible,
            ),
          ),
        ),
        DataColumn(
          label: SizedBox(
            width: 60,
            child: Text(
              "Valor medido (${me.yUnit})",
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
          ),
        ),
        const DataColumn(label: Text("Excluir")),
      ],
      rows:
          chart.chartData.map((item) {
            return DataRow(
              cells: [
                DataCell(Text(item.time.toString())),
                DataCell(Text(item.xValue.toString())),
                DataCell(Text(item.yValue.toString())),
                DataCell(
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () {
                      removeData(item);
                    },
                  ),
                ),
              ],
            );
          }).toList(),
    );
  }

  void goTo(String route) {
    navigator.navigateToPushNamed(route);
  }

  Future<void> addData() async {
    ValueModel temp;
    double value = isManual ? double.parse(yController.text) : readValue;

    if (calibrationSelected) {
      temp = ValueModel(
        id: const Uuid().v1(),
        expId: me.id,
        time: DateTime.now(),
        xValue: chart.calibration.applying(value, ta: chart.ta),
        yValue: value,
      );
    } else {
      temp = ValueModel(
        id: const Uuid().v1(),
        expId: me.id,
        time: DateTime.now(),
        xValue: 0,
        yValue: value,
      );
    }

    await _db.insertData(dataTable, temp.toMap());
    chart.addPoint(temp, addInCalibration: false);
    await dataSyncService.addData(temp.id);

    notifyListeners();
  }

  Future<void> removeData(ValueModel item) async {
    await dataSyncService.removeData(item.id);
    await _db.removeData(item.id);
    chart.removePoint(item, isCalibration: false);
    notifyListeners();
  }
  // bleHandler things

  String get deviceConnected =>
      bleHandler.deviceConnected?.id ?? "No device connected";
  bool get isReading => bleHandler.isReading;

  String getName() {
    if (bleHandler.deviceConnected == null) {
      return "No device connected";
    } else if (bleHandler.deviceConnected!.name.isEmpty) {
      return "Unknown device";
    } else {
      return bleHandler.deviceConnected!.name;
    }
  }

  void startReading() {
    if (bleHandler.connectionStatus == bleDisconnected) {
      navigator.showErrorPopUp(noDeviceConnected, titleError);
      return;
    }
    bleHandler.isReading = true;
    notifyListeners();
    readingPeriod = Timer.periodic(
      Duration(milliseconds: (chart.ta * 1000).toInt()),
      ((timer) async {
        Result<String, String> result = await bleHandler.readCharacteristic(
          deviceConnected,
          _serviceUuid,
          _characteristicUuid,
        );
        if (result is Success) {
          String? value = result.getOrNull();
          readValue = double.parse(value ?? "0");
          if (chart.calibration.type == dynamicCal) {
            addData();
          }
          notifyListeners();
        } else {
          String? msg = result.getFailureOrNull();
          navigator.showErrorPopUp(msg!, titleError);
        }
      }),
    );
  }

  void stopReading() {
    readingPeriod.cancel();
    bleHandler.isReading = false;
    notifyListeners();
  }

  void changeTA() {
    if (bleHandler.isReading == true) {
      stopReading();
      chart.ta = double.parse(taController.text);
      startReading();
    } else {
      chart.ta = double.parse(taController.text);
    }
    taController.clear();
    notifyListeners();
  }

  void refresh() {
    // todo: remover esta função
    fetchDataFromDatabase();
  }
}
