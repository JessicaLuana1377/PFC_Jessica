import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants/calibration_constants.dart';
import 'package:pfc_app/features/calibration/calibration.dart';
import 'package:pfc_app/features/reader/data/dual_value_model.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class CalibrationCartesianChart {
  String xlabel = "xlabel";
  String ylabel = "ylabel";
  String title = 'Gráfico de Demonstração';

  final Calibration calibration;

  CalibrationCartesianChart(this.calibration) {
    calibration.addListener(init);
  }

  final List<DualValueModel> _chartDualData = [];
  final List<DualValueModel> _calibration = [];
  double ta = 1;

  final _dataChangedController = StreamController<void>.broadcast();
  Stream get onDataChanged => _dataChangedController.stream;

  List<DualValueModel> get chartData => _chartDualData;

  void init() {
    if (calibration.type == "Linear") {
      _makeCalibration();
    }
  }

  void update(List<DualValueModel> data) {
    _chartDualData.addAll(data);

    for (int i = 0; i < data.length; i++) {
      calibration.addPoint(point: data[i].yValue, standard: data[i].xValue);
    }

    _notifyDataChanged();
  }

  void _makeCalibration() {
    if (calibration.type == linearCal) {
      calibration.calculate();
      _doingLinear();
      return;
    } else if (calibration.type == dynamicCal) {
      calibration.calculate();
      _doingDynamic();
    } else {
      calibration.calculate();
    }
  }

  void _doingLinear() {
    _calibration.clear();
    DualValueModel begin = DualValueModel(
      id: "id",
      expId: "expId",
      time: DateTime(1),
      xValue: _chartDualData.first.xValue,
      yValue: calibration.applying(_chartDualData.first.yValue),
    );

    DualValueModel end = DualValueModel(
      id: "id",
      expId: "expId",
      time: DateTime(1),
      xValue: _chartDualData.last.xValue,
      yValue: calibration.applying(_chartDualData.last.yValue),
    );

    _calibration.add(begin);
    _calibration.add(end);
    _notifyDataChanged();
  }

  void _doingDynamic() {
    _calibration.clear();
    for (int i = 0; i < _chartDualData.length; i++) {
      DualValueModel temp = DualValueModel(
        id: "id",
        expId: "expId",
        time: DateTime(1),
        xValue: _chartDualData[i].xValue,
        yValue: calibration.applyingDynamic(_chartDualData[i].yValue, ta),
      );
      _calibration.add(temp);
    }
    _notifyDataChanged();
  }

  String getBestTimeUnit() {
    if (_chartDualData.length < 2)
      return "Seconds"; // Precisa de pelo menos 2 pontos

    List<int> differences = [];

    for (int i = 0; i < _chartDualData.length - 1; i++) {
      int diffMs =
          _chartDualData[i + 1].time
              .difference(_chartDualData[i].time)
              .inMilliseconds;
      differences.add(diffMs);
    }

    double avgDiffMs = differences.reduce((a, b) => a + b) / differences.length;

    if (avgDiffMs < 1000) {
      return "Milliseconds"; // Menos de 1 segundo → milissegundos
    }
    if (avgDiffMs < 60000) return "Seconds"; // Menos de 1 minuto → segundos
    if (avgDiffMs < 3600000) return "Minutes"; // Menos de 1 hora → minutos
    if (avgDiffMs < 86400000) return "Hours"; // Menos de 1 dia → horas
    return "Days"; // Acima de 1 dia → dias
  }

  void clear() {
    _chartDualData.clear();
    _calibration.clear();
    _notifyDataChanged();
  }

  void addPoint(DualValueModel newPoint) {
    _chartDualData.add(newPoint);
    calibration.addPoint(point: newPoint.yValue, standard: newPoint.xValue);
    sort();
  }

  void removePoint(DualValueModel value) {
    _chartDualData.remove(value);
    calibration.removePoint(point: value.yValue);
  }

  void sort() {
    _chartDualData.sort((a, b) => a.time.compareTo(b.time));
    //TODO: talvez adicionar um sort no calibration
  }

  void _notifyDataChanged() {
    _dataChangedController.add(null);
  }

  void dispose() {
    _dataChangedController.close();
  }

  Widget buildXYChart() {
    return SfCartesianChart(
      title: ChartTitle(text: title),
      zoomPanBehavior: _zoomPanBehavior,
      primaryXAxis: NumericAxis(title: AxisTitle(text: xlabel)),
      primaryYAxis: NumericAxis(title: AxisTitle(text: ylabel)),
      selectionType: SelectionType.point,
      tooltipBehavior: _tooltipBehavior(),
      series: <CartesianSeries>[
        LineSeries<DualValueModel, double>(
          enableTooltip: true,
          dataSource: _chartDualData,
          xValueMapper: (DualValueModel data, _) => data.xValue,
          yValueMapper: (DualValueModel data, _) => data.yValue,
          markerSettings: const MarkerSettings(isVisible: true),
          // selectionBehavior: _selectionBehavior,
        ),
        LineSeries<DualValueModel, double>(
          enableTooltip: true,
          dataSource: _calibration,
          xValueMapper: (DualValueModel data, _) => data.xValue,
          yValueMapper: (DualValueModel data, _) => data.yValue,
          markerSettings: const MarkerSettings(isVisible: true),
          // selectionBehavior: _selectionBehavior,
        ),
      ],
    );
  }

  _findPoint({required String x, required String y}) {}

  final ZoomPanBehavior _zoomPanBehavior = ZoomPanBehavior(
    enablePinching: true,
    enablePanning: true,
  );

  _tooltipBehavior() {
    return TooltipBehavior(
      enable: true,
      builder: (
        dynamic data,
        dynamic point,
        dynamic series,
        int pointIndex,
        int seriesIndex,
      ) {
        String x = data.data.xValue.toStringAsPrecision(6);
        String y = data.yValue.toStringAsPrecision(6);

        return Container(
          width: 90,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "X: $x",
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "Y: $y",
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 70, child: Divider(color: Colors.white)),
              GestureDetector(
                onTap: () {
                  _findPoint(x: x, y: y);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  width: 70,
                  height: 30,
                  child: const Text(
                    "Remover",
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
