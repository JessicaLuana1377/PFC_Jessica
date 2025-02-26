import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants.dart';
import 'package:pfc_app/features/charts/calibration_cartesian_chart.dart';
import 'package:pfc_app/features/database/db_manipulator.dart';
import 'package:pfc_app/features/reader/data/dual_value_model.dart';
import 'package:pfc_app/features/reader/data/exp_model.dart';

class CalibrationViewModel extends ChangeNotifier {
  final CalibrationCartesianChart chart;
  final DBManipulator _db;
  late ExpModel me; // TODO: fazer deste um value notifier

  CalibrationViewModel(this.chart, this._db);

  TextEditingController aController = TextEditingController();
  TextEditingController bController = TextEditingController();
  TextEditingController xController = TextEditingController();
  TextEditingController yController = TextEditingController();
  TextEditingController taController = TextEditingController();

  Future<void> fetchDataFromDatabase() async {
    final List<Map<String, dynamic>>? data = await _db.getDualData(me.id);
    final Map<String, dynamic>? strings = await _db.getStringData(me.id);
    final Map<String, dynamic>? calibration = await _db.getCalibrationData(
      me.id,
    );

    if (strings != null) {
      chart.title = strings[0][titleCol];
      chart.xlabel = strings[0][xLabelCol];
      chart.ylabel = strings[0][yLabelCol];
    }

    if (calibration != null) {
      chart.calibration.type = calibration[0][typeCol];
      chart.calibration.addParameters(
        gain: double.parse(calibration[0][gainCol]),
        bias: double.parse(calibration[0][biasCol]),
        windowLength: int.parse(calibration[0][windowLengthCol]),
        tau: double.parse(calibration[0][tauCol]),
      );
    }

    if (data != null) {
      List<DualValueModel> dataConverted =
          data.map((map) => DualValueModel.fromMap(map)).toList();
      chart.atualization(dataConverted);
    }

    notifyListeners();
  }

  Widget makeTable() {
    if (chart.chartData.isEmpty) {
      return const Center(child: Text("Nenhum dado."));
    }
    return DataTable(
      columns: const [
        DataColumn(label: Text("Horário")),
        DataColumn(label: Text("X")),
        DataColumn(label: Text("Unidade")),
        DataColumn(label: Text("Y")),
        DataColumn(label: Text("Unidade")),
        DataColumn(label: Text("Excluir")),
      ],
      rows:
          chart.chartData.map((item) {
            return DataRow(
              cells: [
                DataCell(Text(item.time.toString())),
                DataCell(Text(item.xValue.toString())),
                DataCell(Text(item.xUnit)),
                DataCell(Text(item.yValue.toString())),
                DataCell(Text(item.yUnit)),
                DataCell(
                  IconButton(icon: const Icon(Icons.delete), onPressed: () {}),
                ),
              ],
            );
          }).toList(),
    );
  }
}
