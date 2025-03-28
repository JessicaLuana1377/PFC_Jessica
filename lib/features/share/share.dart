import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pfc_app/core/settings/constants/experiment_types.dart';
import 'package:pfc_app/features/reader/data/dual_value_model.dart';
import 'package:pfc_app/features/reader/data/exp_model.dart';
import 'package:share_plus/share_plus.dart';

class ShareService {
  Future<void> shareFile(List<ValueModel> data, ExpModel exp) async {
    File file = await saveAsCsvFile(data, exp); // ou saveAsJsonFile()
    Share.shareXFiles([XFile(file.path)], text: "Confira os dados!");
  }

  Future<File> saveAsCsvFile(List<ValueModel> data, ExpModel exp) async {
    String header = "";
    if (exp.type == readerTypes[0]) {
      header = "time,standart_x(${exp.xUnit}),sensor_y(${exp.yUnit})\n";
    } else if (exp.type == readerTypes[1]) {
      header = "time,calibrated_x(${exp.xUnit}),measured_y(${exp.yUnit})\n";
    }
    String csvString =
        header +
        data
            .map((e) => "${e.time.toIso8601String()},${e.xValue},${e.yValue}")
            .join("\n");

    Directory tempDir = await getTemporaryDirectory();
    File file = File("${tempDir.path}/dados.csv");
    return file.writeAsString(csvString);
  }
}
