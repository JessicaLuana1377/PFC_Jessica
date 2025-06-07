import 'dart:developer' as dev;

import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants/calibration_constants.dart';
import 'package:pfc_app/features/reader/data/calibration_parameters.dart';
import 'package:scidart/numdart.dart';

class Calibration extends ChangeNotifier {
  final List<double> _measuredPoints = [];
  final List<double> _standardPoints = [];
  final List<double> _movingAverage = [];
  double xOldValueAp = 0;
  double yOldValueAp = 0;
  double xOldValueCE = 0;
  double yOldValueCE = 0;

  List<String> types = [linearCal, dynamicCal, interCal, movingAverageCal];
  String type = "Linear";

  CalibrationParameters parameters = CalibrationParameters();

  List<double> get measuredPoints => _measuredPoints;

  void clear() {
    _measuredPoints.clear();
    _standardPoints.clear();
    _movingAverage.clear();
    xOldValueAp = 0;
    yOldValueAp = 0;
    xOldValueCE = 0;
    yOldValueCE = 0;
    notifyListeners();
  }

  void tryAgain() {
    xOldValueCE = 0;
    yOldValueCE = 0;
  }

  void addPoint({required double point, double standard = 0}) {
    dev.log("point: $point, standart: $standard");
    _measuredPoints.add(point);
    _standardPoints.add(standard);
    notifyListeners();
  }

  void removePoint({required double point}) {
    int index = _measuredPoints.indexOf(point);
    _measuredPoints.removeAt(index);
    _standardPoints.removeAt(index);
    notifyListeners();
  }

  void addInput(double input, double inputTime) {
    dev.log(
      "\x1B[31input: $input, inputTime: $inputTime\x1B[0m",
      name: "Calibration",
    );
    parameters.input = input;
    parameters.inputTime = inputTime;
  }

  void addParameters(double gain, double bias, double tau, int windowLength) {
    switch (type) {
      case "Linear":
        parameters.partialUpdate(newGain: gain, newBias: bias);
        break;
      case "Média Movel":
        parameters.partialUpdate(newWindowLength: windowLength);
        break;
      case "Dinâmica":
        parameters.partialUpdate(newGain: gain, newTau: tau);
        break;
      default:
        break;
    }
  }

  void calculate({double ta = 0}) {
    switch (type) {
      case "Linear":
        _makeLinearRegression();
      case "Dinâmica":
        _calculateDynamicParameters(ta);
      default:
      //TODO: colocar algo aqui
    }
  }

  double applying(double value, {double ta = 0}) {
    dev.log("applying; value: $value", name: "calibration");
    switch (type) {
      case "Linear":
        return applyingLinearRegression(value);
      case "Dinâmica":
        return applyingDynamic(value, ta);
      case "Interpolação":
        return applyingInterpolation(value);
      case "Média Movel":
        return applyingMovingAverage(value);
      default:
        //TODO: colocar algo aqui
        return 0;
    }
  }

  double applyingLinearRegression(double value) {
    return (value - parameters.bias) / parameters.gain;
  }

  double applyingInterpolation(double value) {
    if (_measuredPoints.isEmpty) return value;

    for (int i = 0; i < _measuredPoints.length - 1; i++) {
      if (value >= _measuredPoints[i] && value <= _measuredPoints[i + 1]) {
        double x1 = _measuredPoints[i];
        double y1 = _standardPoints[i];
        double x2 = _measuredPoints[i + 1];
        double y2 = _standardPoints[i + 1];

        return y1 + ((y2 - y1) / (x2 - x1)) * (value - x1);
      }
    }

    return value;
  }

  double applyingMovingAverage(double value) {
    _movingAverage.add(value);

    while (_movingAverage.length > parameters.windowLength) {
      _movingAverage.removeAt(0);
    }

    return _movingAverage.reduce((a, b) => a + b) / _movingAverage.length;
  }

  double applyingDynamic(double value, double ta) {
    double a0 = 1 + (parameters.tau * 2 / ta);
    double a1 = 1 - (parameters.tau * 2 / ta);
    double b0 = 1 + (parameters.bias * 2 / ta);
    double b1 = 1 - (parameters.bias * 2 / ta);

    double output = (a0 * value + a1 * xOldValueAp - b1 * yOldValueAp) / b0;
    // Atualiza valores anteriores
    xOldValueAp = value;
    yOldValueAp = output;

    return output;
  }

  void _makeLinearRegression() {
    if (_measuredPoints.isNotEmpty) {
      var y = Array2d.fromVector(
        Array(_measuredPoints),
        _measuredPoints.length,
      );
      var x =
          _standardPoints + List.generate(_standardPoints.length, (_) => 1.0);
      var X = Array2d.fromVector(Array(x), _standardPoints.length);

      var g = matrixDot(matrixInverse(X), y);

      parameters.gain = g.first.first;
      parameters.bias = g.last.first;
    }
  }

  void _calculateDynamicParameters(double ta) {
    if (_measuredPoints.isNotEmpty) {
      final n = _measuredPoints.length;
      final y = List.filled(n, 0.0);
      for (int i = 1; i < n; i++) {
        y[i] = _measuredPoints[i] - _measuredPoints[0];
      }

      var Y = Array2d.fromVector(Array(y.sublist(1)), n - 1);
      var x =
          y.sublist(0, n - 1) +
          List.generate(
            n - 1,
            (int index) =>
                _standardPoints[index] > parameters.inputTime
                    ? parameters.input
                    : 0,
          );
      var X = Array2d.fromVector(Array(x), n - 1);

      var g = matrixDot(matrixInverse(X), Y);

      final beta = g.first.first;
      final alpha = g.last.first;

      parameters.gain = alpha / (1 - beta);
      parameters.tau = -ta / log(beta);
      dev.log(
        "ganho: ${parameters.gain}, tau: ${parameters.tau}",
        name: "vai dar certo",
      );
      dev.log(
        "input: ${parameters.input}, inputtime: ${parameters.inputTime}",
        name: "vai dar certo",
      );
    }
  }

  double calibrationEquation(double value, {double ta = 0, double offset = 0}) {
    switch (type) {
      case "Linear":
        return calibrationEquationLinear(value);
      case "Dinâmica":
        return calibrationEquationDynamic(value, ta, offset);
      default:
        //TODO: colocar algo aqui
        return 0;
    }
  }

  double calibrationEquationLinear(double value) {
    dev.log(
      "calibrationEquationLinear; ${parameters.bias}; ${parameters.gain}, $value",
      name: "calibration",
    );
    return parameters.gain * value + parameters.bias;
  }

  double calibrationEquationDynamic(double value, double ta, double offset) {
    final b0 = 1 + parameters.tau * 2 / ta;
    final b1 = 1 - parameters.tau * 2 / ta;

    final result = (value + xOldValueCE) * parameters.gain - b1 * yOldValueCE;

    xOldValueCE = value;
    yOldValueCE = result / b0;
    return yOldValueCE + offset;
  }
}
