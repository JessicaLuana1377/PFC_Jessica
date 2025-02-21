import 'package:flutter/material.dart';
import 'package:pfc_app/features/charts/custom_cartesian_chart.dart';
import 'package:pfc_app/features/database/db_manipulator.dart';
import 'package:pfc_app/features/reader/data/exp_model.dart';
import 'package:pfc_app/features/reader/data/single_value_model.dart';

class ReaderViewModel extends ChangeNotifier {
  final CustomCartesianChart chart;
  final DBManipulator _db;
  late ExpModel me; // TODO: fazer deste um value notifier

  ReaderViewModel(this.chart, this._db);

  bool addCalibration = false;
  TextEditingController aController = TextEditingController();
  TextEditingController bController = TextEditingController();
  TextEditingController xController = TextEditingController();
  TextEditingController yController = TextEditingController();
  TextEditingController taController = TextEditingController();

  Future<void> fetchDataFromDatabase() async {
    final List<Map<String, dynamic>> maps = await _db.getSingleData(me.id);

    List<SingleValueModel> data =
        maps.map((map) => SingleValueModel.fromMap(map)).toList();

    for (int i = 0; i < data.length; i++) {
      chart.addPoint(data[i]);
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
        DataColumn(label: Text("Unidade")),
        DataColumn(label: Text("Excluir")),
      ],
      rows:
          chart.chartData.map((item) {
            return DataRow(
              cells: [
                DataCell(Text(item.time.toString())),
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
