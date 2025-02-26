import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pfc_app/features/reader/domain/data_value_entity.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class CustomCartesianChart {
  String xlabel = "xlabel";
  String ylabel = "ylabel";
  String title = "title";

  final List<DataValueEntity> _chartData = [];
  final _dataChangedController = StreamController<void>.broadcast();
  Stream get onDataChanged => _dataChangedController.stream;

  List<DataValueEntity> get chartData => _chartData;

  final ZoomPanBehavior _zoomPanBehavior = ZoomPanBehavior(
    enablePinching: true,
    enablePanning: true,
  );

  void clear() {
    _chartData.clear();
    _notifyDataChanged();
  }

  void addPoint(DataValueEntity newPoint) {
    _chartData.add(newPoint);
    sort();
  }

  void removePoint(DataValueEntity value) {
    _chartData.remove(value);
    _notifyDataChanged();
  }

  void sort() {
    _chartData.sort((a, b) => a.time.compareTo(b.time));
    _notifyDataChanged();
  }

  void _notifyDataChanged() {
    _dataChangedController.add(null);
  }

  void dispose() {
    _dataChangedController.close();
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
      tooltipBehavior: _tooltipBehavior(),
      series: <CartesianSeries>[
        LineSeries<DataValueEntity, DateTime>(
          enableTooltip: true,
          dataSource: _chartData,
          xValueMapper: (DataValueEntity data, _) => data.time,
          yValueMapper: (DataValueEntity data, _) => data.yValue,
          markerSettings: const MarkerSettings(isVisible: true),
          // selectionBehavior: _selectionBehavior,
        ),
      ],
    );
  }

  _findPoint({required String x, required String y}) {}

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
        String x = data.time.toString();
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
