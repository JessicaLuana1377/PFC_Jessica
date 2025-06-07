import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants/ble_constants.dart';
import 'package:pfc_app/core/settings/constants/calibration_constants.dart';
import 'package:pfc_app/core/settings/constants/messages.dart';
import 'package:pfc_app/core/settings/constants/sql_constants.dart';
import 'package:pfc_app/core/utils/result.dart';
import 'package:pfc_app/features/ble/data/ble_handler.dart';
import 'package:pfc_app/features/charts/calibration_cartesian_chart.dart';
import 'package:pfc_app/features/cloud/data_sync_service.dart';
import 'package:pfc_app/features/database/db_manipulator.dart';
import 'package:pfc_app/features/reader/data/dual_value_model.dart';
import 'package:pfc_app/features/reader/data/exp_model.dart';
import 'package:pfc_app/features/share/share.dart';
import 'package:pfc_app/navigation/navigator_service.dart';
import 'package:uuid/uuid.dart';

class CalibrationViewModel extends ChangeNotifier {
  final CalibrationCartesianChart chart;
  final DBManipulator _db;
  final NavigatorService navigator;
  final ExpModel me;
  final ShareService share;
  final BleHandler bleHandler;
  final DataSyncService dataSyncService;

  CalibrationViewModel(
    this.chart,
    this._db,
    this.navigator,
    this.share,
    this.bleHandler, {
    required this.me,
    required this.dataSyncService,
  }) {
    fetchDataFromDatabase(doCalibration: true);
  }

  bool isManual = true;
  bool showEditingFields = false;
  double readValue = 0;
  TextEditingController xController = TextEditingController();
  TextEditingController yController = TextEditingController();
  TextEditingController taController = TextEditingController();
  TextEditingController inputController = TextEditingController();

  final String _serviceUuid = "4fafc201-1fb5-459e-8fcc-c5c9c331914b";
  final String _characteristicUuid = "beb5483e-36e1-4688-b7f5-ea07361b26a8";

  late Timer readingPeriod;

  double get ta => chart.ta;
  String get type => chart.calibration.type;

  void shareFile() {
    List<ValueModel> data = chart.chartData;
    share.shareFile(data, me);
  }

  @override
  void dispose() {
    readingPeriod.cancel();
    xController.dispose();
    yController.dispose();
    taController.dispose();
    inputController.dispose();
    bleHandler.isReading = false;
    super.dispose();
  }

  Future<void> retry() async {
    chart.clear();

    final List<Map<String, dynamic>>? data = await _db.getData(me.id);
    if (data != null) {
      for (var item in data) {
        await dataSyncService.removeData(item[idCol]);
      }
    }

    _db.removeAllDataFrom(expIdCol, me.id);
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
    _db.updateData(expTable, me.toMap());
    _db.updateData(stringDataTable, temp);
    await dataSyncService.uptadeExp(xUnit: me.xUnit, yUnit: me.yUnit);
    await dataSyncService.updateStringData(me.id);
  }

  Future<void> saveCalibrationData() async {
    Map<String, String> temp = {
      idCol: me.id,
      typeCol: chart.calibration.type,
      gainCol: chart.calibration.parameters.gain.toString(),
      biasCol: chart.calibration.parameters.bias.toString(),
      tauCol: chart.calibration.parameters.tau.toString(),
      windowLengthCol: chart.calibration.parameters.windowLength.toString(),
      inputCol: chart.calibration.parameters.input.toString(),
      inputTimeCol: chart.calibration.parameters.inputTime.toString(),
    };

    await _db.updateData(calibrationDataTable, temp);
    if (temp[idCol] != null) {
      await dataSyncService.updateCalibrationData(temp[idCol]!);
    }
  }

  void addInput() {
    double time = DateTime.now().millisecondsSinceEpoch.toDouble();
    chart.calibration.addInput(double.parse(inputController.text), time);

    saveCalibrationData();
  }

  Future<void> fetchDataFromDatabase({bool doCalibration = false}) async {
    final List<Map<String, dynamic>>? data = await _db.getData(me.id);
    final Map<String, dynamic>? strings = await _db.getStringData(me.id);
    final Map<String, dynamic>? calibration = await _db.getCalibrationData(
      me.id,
    );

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
    }

    if (data != null) {
      List<ValueModel> dataConverted =
          data.map((map) => ValueModel.fromMap(map)).toList();
      chart.update(dataConverted);
    }

    if (doCalibration) {
      chart.doCalibrationEquation();
    }

    notifyListeners();
  }

  void receivingSelectedCalibration(int value) {
    chart.calibration.type = chart.calibration.types[value];
    if (type == dynamicCal) {
      isManual = false;
    }

    notifyListeners();
  }

  int getCalibrationTypeIndex() {
    int index = chart.calibration.types.indexOf(chart.calibration.type);
    return index;
  }

  Future<void> addData() async {
    ValueModel temp;

    if (chart.calibration.type == dynamicCal) {
      temp = ValueModel(
        id: const Uuid().v1(),
        expId: me.id,
        time: DateTime.now(),
        xValue: DateTime.now().millisecondsSinceEpoch.toDouble(),
        yValue: readValue,
      );
    } else {
      temp = ValueModel(
        id: const Uuid().v1(),
        expId: me.id,
        time: DateTime.now(),
        xValue: double.parse(xController.text),
        yValue: isManual ? double.parse(yController.text) : readValue,
      );
    }
    log("yValue: ${temp.yValue}, xValue: ${temp.xValue}");

    await _db.insertData(dataTable, temp.toMap());
    chart.addPoint(temp);
    await dataSyncService.addData(temp.id);

    notifyListeners();
  }

  Future<void> removeData(ValueModel item) async {
    await dataSyncService.removeData(item.id);
    await _db.removeData(item.id);
    chart.removePoint(item);
    notifyListeners();
  }

  Widget makeTable() {
    if (chart.chartData.isEmpty) {
      return const Center(child: Text("Nenhum dado."));
    }
    return DataTable(
      columnSpacing: 12.0,
      dataRowMaxHeight: 80.0,
      columns: [
        const DataColumn(
          label: Expanded(
            child: SizedBox(width: 80, child: Text("Horário", softWrap: true)),
          ),
        ),
        DataColumn(
          label: SizedBox(
            width: 70,
            child: Text(
              "X - Padrão (${me.xUnit})",
              softWrap: true,
              maxLines: 3,
              overflow: TextOverflow.visible,
            ),
          ),
        ),
        DataColumn(
          label: SizedBox(
            width: 70,
            child: Text(
              "Y - Sensor (${me.yUnit})",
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
                DataCell(
                  SizedBox(
                    width: 80,
                    child: Text(
                      item.time.toString(),
                      softWrap: true,
                      maxLines: 3,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ),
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

  Future<void> calculate() async {
    chart.makeCalibration();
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
    if (bleHandler.isReading) {
      stopReading();
      chart.ta = double.parse(taController.text);
      startReading();
    } else {
      chart.ta = double.parse(taController.text);
    }
    taController.clear();
    notifyListeners();
  }
}
