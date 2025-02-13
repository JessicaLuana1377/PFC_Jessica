import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pfc_app/temporario/classTypes/chart_data.dart';
import 'package:scidart/numdart.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class CustomCartesianChart {
  final String xlabel;
  final String ylabel;

  double a_eq = 0;
  double b_eq = 0;

  CustomCartesianChart({this.xlabel = 'Sensor', this.ylabel = 'Padrão'}) {
    makeRegression();

    subscription = _dataChangedController.stream.listen((_) {
      makeRegression();
    });

    _tooltipBehavior = TooltipBehavior(
        enable: true,
        builder: (dynamic data, dynamic point, dynamic series, int pointIndex,
            int seriesIndex) {
          ChartData ponto = data;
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
                  "X: ${ponto.x.toStringAsPrecision(6)}",
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "Y: ${ponto.y.toStringAsPrecision(6)}",
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(
                  width: 70,
                  child: Divider(
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    print("Removendo ponto: x = ${ponto.x}");
                    removePoint(ponto);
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
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                )
              ],
            ),
          );
        });
  }

  // List<ChartData> _chartData = [];
  final List<ChartData> _chartData = [
    ChartData(1, 24),
    ChartData(2, 20),
    ChartData(3, 35),
    ChartData(4, 27),
    ChartData(5, 30),
    ChartData(6, 41),
    ChartData(7, 26)
  ];
  final List<ChartData> _linearRegression = [];
  final _dataChangedController = StreamController<void>.broadcast();
  Stream get onDataChanged => _dataChangedController.stream;
  late final StreamSubscription subscription;

  final ZoomPanBehavior _zoomPanBehavior = ZoomPanBehavior(
    enablePinching: true,
    enablePanning: true,
  );
  late final TooltipBehavior _tooltipBehavior;

  void makeRegression() {
    var y = Array2d.fromVector(
        Array(_chartData.map((point) => point.y).toList()), _chartData.length);
    var x = _chartData.map((point) => point.x).toList() +
        List.generate(_chartData.length, (_) => 1.0);
    // var ones = Array(List.generate(_chartData.length, (_) => 1.0));
    var X = Array2d.fromVector(Array(x), _chartData.length);
    var g = matrixDot(matrixInverse(X), y);
    for (int i = 0; i < g.length; i++) {
      print("G[$i]");
    }

    a_eq = g.first.first;
    b_eq = g.last.first;

    if (_chartData.isNotEmpty) {
      ChartData begin = ChartData(
          _chartData[0].x, _chartData[0].x * g.first.first + g.last.first);
      ChartData end = ChartData(_chartData[_chartData.length - 1].x,
          _chartData[_chartData.length - 1].x * g.first.first + g.last.first);
      _linearRegression.clear();
      _linearRegression.add(begin);
      _linearRegression.add(end);
    }
  }

  void clear() {
    _chartData.clear();
    _notifyDataChanged();
  }

  void addPoint(String xValue, String yValue, BuildContext context) {
    try {
      final newPoint = ChartData.fromStrings(xValue, yValue);
      _chartData.add(newPoint);
    } catch (e) {
      // Exibe uma mensagem de erro se os valores não forem válidos
    }
  }

  void removePoint(ChartData value) {
    _chartData.remove(value);
    _notifyDataChanged();
  }

  void sort() {
    _chartData.sort((a, b) => a.x.compareTo(b.x));
    _notifyDataChanged();
  }

  void _notifyDataChanged() {
    _dataChangedController.add(null);
  }

  void dispose() {
    _dataChangedController.close();
  }

  Widget build() {
    return Expanded(
        child: SfCartesianChart(
      title: ChartTitle(text: 'Gráfico de Demonstração'),
      zoomPanBehavior: _zoomPanBehavior,
      primaryXAxis: NumericAxis(title: AxisTitle(text: xlabel)),
      primaryYAxis: NumericAxis(title: AxisTitle(text: ylabel)),
      selectionType: SelectionType.point,
      tooltipBehavior: _tooltipBehavior,
      series: <CartesianSeries>[
        LineSeries<ChartData, double>(
            enableTooltip: true,
            dataSource: _chartData,
            xValueMapper: (ChartData data, _) => data.x,
            yValueMapper: (ChartData data, _) => data.y,
            markerSettings: const MarkerSettings(
              isVisible: true,
            )
            // selectionBehavior: _selectionBehavior,
            ),
        LineSeries<ChartData, double>(
            enableTooltip: true,
            dataSource: _linearRegression,
            xValueMapper: (ChartData data, _) => data.x,
            yValueMapper: (ChartData data, _) => data.y,
            markerSettings: const MarkerSettings(
              isVisible: true,
            )
            // selectionBehavior: _selectionBehavior,
            ),
      ],
    ));
  }
}
