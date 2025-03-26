import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants/calibration_constants.dart';
import 'package:pfc_app/core/settings/constants/sql_constants.dart';
import 'package:pfc_app/features/calibration/calibration.dart';
import 'package:pfc_app/features/charts/custom_cartesian_chart.dart';
import 'package:pfc_app/features/database/db_manipulator.dart';
import 'package:pfc_app/features/reader/data/calibration_parameters.dart';
import 'package:pfc_app/features/reader/data/exp_model.dart';
import 'package:pfc_app/features/reader/data/single_value_model.dart';

class ReaderViewModel extends ChangeNotifier {
  final CustomCartesianChart chart;
  final DBManipulator _db;
  late ExpModel me; // TODO: fazer deste um value notifier

  ReaderViewModel(this.chart, this._db);

  bool addCalibration = false;
  bool showEditingFields = false;
  bool calibrationSelected = false;
  bool calibrarionSelectedIsExp = false;
  TextEditingController aController = TextEditingController();
  TextEditingController bController = TextEditingController();
  TextEditingController xController = TextEditingController();
  TextEditingController yController = TextEditingController();
  TextEditingController taController = TextEditingController();
  TextEditingController titleController = TextEditingController();

  Calibration calibrationClass = Calibration();

  int? calibrationType; //TODO: arrumar isso aqui

  final List<ExpModel> existingCalibrations = [];
  final List<String> calibrationOptions = [];

  Future<void> fetchDataFromDatabase() async {
    final List<Map<String, dynamic>>? maps = await _db.getSingleData(me.id);
    if (maps == null) return;

    List<SingleValueModel> data =
        maps.map((map) => SingleValueModel.fromMap(map)).toList();

    for (int i = 0; i < data.length; i++) {
      chart.addPoint(data[i]);
    }
    notifyListeners();
  }

  void fetchCalibrationDataFromDatabase() async {
    calibrationOptions.clear();
    existingCalibrations.clear();
    final List<Map<String, dynamic>>? maps = await _db.getExperimentsOfType(
      me.projectId,
      "Calibração", //TODO: mudar isso aqui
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

  void saveNames() {
    //TODO: escrever os dados de xlabel, ylabel e title no sql
  }

  void newParameters(CalibrationParameters parameters) {
    calibrationClass.parameters.completeUpdate(
      parameters.gain,
      parameters.bias,
      parameters.tau,
      parameters.windowLength,
    );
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
      calibrationClass.type = existingCalibrations[value].type;
      Map<String, dynamic>? data = await _db.getCalibrationData(
        existingCalibrations[value].id,
      );
      // TODO: se for null
      if (data != null) {
        calibrationClass.parameters.completeUpdate(
          data[gainCol],
          data[biasCol],
          data[tauCol],
          data[windowLengthCol],
        );
      }

      calibrarionSelectedIsExp = true;
    } else {
      List<String> options = [movingAverageCal, linearCal, dynamicCal];
      calibrationClass.type = options[value - n];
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
        DataColumn(label: Text("Valor")),
        DataColumn(label: Text("Excluir")),
      ],
      rows:
          chart.chartData.map((item) {
            return DataRow(
              cells: [
                DataCell(Text(item.time.toString())),
                DataCell(Text(item.yValue.toString())),
                DataCell(
                  IconButton(icon: const Icon(Icons.delete), onPressed: () {}),
                ),
              ],
            );
          }).toList(),
    );
  }

  //
  // Widget makeOptionalCalibrationFields() {
  //   bool someoneIsEmpty = false;
  //   bool isMovingAverage = calibrationClass.type == movingAverageCal;
  //   String first = "";
  //   String second = "";
  //   TextEditingController fController = TextEditingController();
  //   TextEditingController sController = TextEditingController();
  //   switch (calibrationClass.type) {
  //     case linearCal:
  //       first = "a";
  //       second = "b";
  //       break;
  //     case dynamicCal:
  //       first = "K";
  //       second = "tau";
  //       break;
  //     case movingAverageCal:
  //       first = "Largura";
  //       break;
  //     default:
  //       break;
  //   }
  //   return StatefulBuilder(
  //     builder: (context, setState) {
  //       return Column(
  //         children: [
  //           if (someoneIsEmpty)
  //             const Text(
  //               "Preencha todos os campos",
  //               style: TextStyle(color: Colors.red),
  //             ),
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.center,
  //             children: [
  //               const Text("Parametros: "),
  //               const SizedBox(width: 15),
  //               SizedBox(
  //                 width: isMovingAverage ? 100 : 80,
  //                 child: styledTextField(
  //                   first,
  //                   fController,
  //                   false,
  //                   keyboardType: const TextInputType.numberWithOptions(
  //                     decimal: true,
  //                   ),
  //                 ),
  //               ),
  //               const SizedBox(width: 15),
  //               if (!isMovingAverage)
  //                 SizedBox(
  //                   width: 80,
  //                   child: styledTextField(
  //                     second,
  //                     sController,
  //                     false,
  //                     keyboardType: const TextInputType.numberWithOptions(
  //                       decimal: true,
  //                     ),
  //                   ),
  //                 ),
  //               const SizedBox(width: 15),
  //               ElevatedButton(
  //                 onPressed: () {
  //                   if (isMovingAverage) {
  //                     sController.text = "0";
  //                   }
  //                   if (fController.text.isEmpty ||
  //                       (sController.text.isEmpty)) {
  //                     setState(() {
  //                       someoneIsEmpty = true;
  //                     });
  //                   } else {
  //                     setState(() {
  //                       someoneIsEmpty = false;
  //                     });
  //                     calibrationClass.addParameters(
  //                       gain: double.parse(fController.text),
  //                       bias: double.parse(sController.text),
  //                       tau: double.parse(sController.text),
  //                       windowLength: int.parse(fController.text),
  //                     );
  //                     fController.clear();
  //                     sController.clear();
  //                     notifyListeners();
  //                   }
  //                 },
  //                 child: const Text("Aplicar"),
  //               ),
  //             ],
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }
  //
  // Widget makeCalibrationEquation() {
  //   String type = calibrationClass.type;
  //   TextEditingController controller = TextEditingController();
  //   return Column(
  //     children: [
  //       Text("Tipo: $type"),
  //       const SizedBox(height: 15),
  //       if (type == linearCal)
  //         Text(
  //           "Equação: y = ${calibrationClass.gainP}x + ${calibrationClass.biasP}",
  //         ),
  //       if (type == dynamicCal)
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             const Text("Equação: G(s) = "),
  //             SizedBox(
  //               width: 80,
  //               child: dynamicEquation(
  //                 calibrationClass.gainP.toString(),
  //                 calibrationClass.tauP.toString(),
  //               ),
  //             ),
  //           ],
  //         ),
  //       if (type == movingAverageCal)
  //         Column(
  //           children: [
  //             Text("Janela deslizante: ${calibrationClass.windowLengthP}"),
  //           ],
  //         ),
  //     ],
  //   );
  // }
  //
  // Widget dynamicEquation(String gain, String tau) {
  //   return RichText(
  //     text: TextSpan(
  //       style: const TextStyle(color: Colors.black, fontSize: 18),
  //       children: [
  //         WidgetSpan(
  //           child: FractionallySizedBox(
  //             widthFactor: 1.0,
  //             child: Column(
  //               children: [
  //                 Text(
  //                   gain,
  //                   style: const TextStyle(fontWeight: FontWeight.bold),
  //                 ),
  //                 const Divider(thickness: 1, color: Colors.black, height: 2),
  //                 Row(
  //                   mainAxisSize: MainAxisSize.min,
  //                   children: [
  //                     Text(
  //                       tau,
  //                       style: const TextStyle(fontStyle: FontStyle.italic),
  //                     ),
  //                     const Text("s + 1"),
  //                   ],
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
}
