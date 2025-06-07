import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pfc_app/core/settings/constants/calibration_constants.dart';
import 'package:pfc_app/features/calibration/calibration.dart';
import 'package:pfc_app/features/reader/data/dual_value_model.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class CalibrationCartesianChart {
  String xlabel = "xlabel";
  String ylabel = "ylabel";
  String title = "title";

  final Calibration calibration;

  CalibrationCartesianChart(this.calibration);

  bool showFirstCurve = true;
  bool showSecundCurve = false;

  final List<ValueModel> _chartData = [];
  final List<ValueModel> _calibration = [];
  double ta = 1;

  final _dataChangedController = StreamController<void>.broadcast();
  Stream get onDataChanged => _dataChangedController.stream;

  List<ValueModel> get chartData => List.from(_chartData);

  void update(List<ValueModel> data, {addInCalibration = true}) {
    _chartData.addAll(data);

    if (addInCalibration) {
      int oldValue = data[0].time.millisecondsSinceEpoch;
      int len = data.length;
      ta = 0;
      for (int i = 0; i < len; i++) {
        int newValue = data[i].time.millisecondsSinceEpoch;
        ta = (newValue - oldValue) / (len * 1000) + ta;
        oldValue = newValue;
        calibration.addPoint(point: data[i].yValue, standard: data[i].xValue);
      }
    }

    _notifyDataChanged();
  }

  void makeCalibration() {
    if (calibration.type == linearCal) {
      calibration.calculate();
      _doingLinear();
      return;
    } else if (calibration.type == dynamicCal) {
      calibration.calculate(ta: ta);
      _doingDynamic();
    } else {
      calibration.calculate();
    }
  }

  void doCalibrationEquation() {
    _calibration.clear();
    if (calibration.type == linearCal) {
      _doingLinear();
    } else if (calibration.type == dynamicCal) {
      _doingDynamic();
    }
  }

  void _doingLinear() {
    _calibration.clear();
    ValueModel begin = ValueModel(
      id: "id",
      expId: "expId",
      time: DateTime(1),
      xValue: _chartData.first.xValue,
      yValue: calibration.calibrationEquation(_chartData.first.xValue),
    );

    ValueModel end = ValueModel(
      id: "id",
      expId: "expId",
      time: DateTime(2),
      xValue: _chartData.last.xValue,
      yValue: calibration.calibrationEquation(_chartData.last.xValue),
    );

    _calibration.add(begin);
    _calibration.add(end);
    _notifyDataChanged();
  }

  void _doingDynamic() {
    _calibration.clear();
    calibration.tryAgain();
    for (int i = 0; i < _chartData.length; i++) {
      ValueModel temp = ValueModel(
        id: "id",
        expId: "expId",
        time: DateTime(1),
        xValue: _chartData[i].xValue,
        yValue: calibration.calibrationEquation(
          _chartData[i].xValue > calibration.parameters.inputTime
              ? calibration.parameters.input
              : 0,
          ta: ta,
          offset: _chartData[0].yValue,
        ),
      );
      _calibration.add(temp);
    }
    _notifyDataChanged();
  }

  String getBestTimeUnit() {
    if (_chartData.length < 2) {
      return "Seconds"; // Precisa de pelo menos 2 pontos
    }

    List<int> differences = [];

    for (int i = 0; i < _chartData.length - 1; i++) {
      int diffMs =
          _chartData[i + 1].time.difference(_chartData[i].time).inMilliseconds;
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
    _chartData.clear();
    _calibration.clear();
    calibration.clear();
    _notifyDataChanged();
  }

  void addPoint(ValueModel newPoint, {bool addInCalibration = true}) {
    _chartData.add(newPoint);
    if (addInCalibration) {
      calibration.addPoint(point: newPoint.yValue, standard: newPoint.xValue);

      if (calibration.type == linearCal) {
        makeCalibration();
      }
    }
    _notifyDataChanged();
  }

  void removePoint(ValueModel value, {isCalibration = true}) {
    _chartData.remove(value);
    if (isCalibration) {
      calibration.removePoint(point: value.yValue);
      if (calibration.type == linearCal) {
        makeCalibration();
      }
    }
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
      tooltipBehavior: TooltipBehavior(enable: true),
      series: <CartesianSeries>[
        LineSeries<ValueModel, double>(
          enableTooltip: true,
          dataSource: _chartData,
          xValueMapper: (ValueModel data, _) => data.xValue,
          yValueMapper: (ValueModel data, _) => data.yValue,
          markerSettings: const MarkerSettings(isVisible: true),
        ),
        LineSeries<ValueModel, double>(
          enableTooltip: true,
          dataSource: _calibration,
          xValueMapper: (ValueModel data, _) => data.xValue,
          yValueMapper: (ValueModel data, _) => data.yValue,
          markerSettings: const MarkerSettings(isVisible: true),
        ),
      ],
    );
  }

  Widget buildTimeChart() {
    return SfCartesianChart(
      title: ChartTitle(text: title),
      zoomPanBehavior: _zoomPanBehavior,
      primaryXAxis: DateTimeAxis(
        title: AxisTitle(text: xlabel),
        dateFormat: DateFormat('HH:mm:ss.SSS'),
        intervalType: DateTimeIntervalType.seconds,
      ),
      primaryYAxis: NumericAxis(title: AxisTitle(text: ylabel)),
      selectionType: SelectionType.point,
      tooltipBehavior: TooltipBehavior(enable: true),
      series: <CartesianSeries>[
        if (showFirstCurve)
          LineSeries<ValueModel, DateTime>(
            enableTooltip: true,
            dataSource: _chartData,
            xValueMapper: (ValueModel data, _) => data.time,
            yValueMapper: (ValueModel data, _) => data.yValue,
            markerSettings: const MarkerSettings(isVisible: true),
          ),
        if (showSecundCurve)
          LineSeries<ValueModel, DateTime>(
            enableTooltip: true,
            dataSource: _chartData,
            xValueMapper: (ValueModel data, _) => data.time,
            yValueMapper: (ValueModel data, _) => data.xValue,
            markerSettings: const MarkerSettings(isVisible: true),
          ),
      ],
    );
  }

  final ZoomPanBehavior _zoomPanBehavior = ZoomPanBehavior(
    enablePinching: true,
    enablePanning: true,
  );
}
