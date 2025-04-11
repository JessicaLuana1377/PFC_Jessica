import 'dart:developer' as dev;

import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants/calibration_constants.dart';
import 'package:pfc_app/features/reader/data/calibration_parameters.dart';
import 'package:scidart/numdart.dart';

class Calibration extends ChangeNotifier {
  final List<double> _measuredPoints = [];
  final List<double> _standardPoints = [];
  final List<double> _movingAverage = [];
  double xOldValue = 0;
  double yOldValue = 0;

  List<String> types = [linearCal, dynamicCal, interCal, movingAverageCal];
  String type = "Linear";

  CalibrationParameters parameters = CalibrationParameters();
  double _input = 1;
  double _inputTime = 0;

  List<double> get measuredPoints => _measuredPoints;

  void clear() {
    _measuredPoints.clear();
    _standardPoints.clear();
    _movingAverage.clear();
    xOldValue = 0;
    yOldValue = 0;
    notifyListeners();
  }

  void addPoint({required double point, double standard = 0}) {
    dev.log("point: $point, standart: $standard");
    _measuredPoints.add(point);
    _standardPoints.add(standard);
    notifyListeners();
  }

  void removePoint({required double point}) {
    int index = _measuredPoints.indexOf(point);
    _measuredPoints.remove(index);
    _standardPoints.removeAt(index);
    notifyListeners();
  }

  void addInput(double input, double inputTime) {
    dev.log(
      "\x1B[31input: $input, inputTime: $inputTime\x1B[0m",
      name: "Calibration",
    );
    _input = input;
    _inputTime = inputTime;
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

  void calculate() {
    switch (type) {
      case "Linear":
        _makeLinearRegression();
      case "Dinâmica":
        _calculateDynamicParameters(_input, _inputTime);
      default:
      //TODO: colocar algo aqui
    }
  }

  double applying(double value, {double ta = 0}) {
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
    // double a0 =
    //     (1 + ta / (2 * parameters.bias)) / (1 + ta / (2 * parameters.tau));
    // double a1 =
    //     (-1 + ta / (2 * parameters.bias)) / (1 + ta / (2 * parameters.tau));
    // double b1 =
    //     (-1 + ta / (2 * parameters.tau)) / (1 + ta / (2 * parameters.tau));
    //
    // double Gcorr = 1;
    // (1 + ta / (2 * parameters.bias)) / (1 + ta / (2 * parameters.tau));
    // Aplicação do compensador
    // double saidaAtual = Gcorr * (a0 * value + a1 * xOldValue - b1 * yOldValue);

    double k =
        (1 + parameters.gain) /
        (1 + parameters.gain * (parameters.bias / parameters.tau));

    double a0 = 2 * parameters.bias + ta;
    double a1 = ta - 2 * parameters.bias;
    double b0 = 2 * parameters.tau + ta;
    double b1 = ta - 2 * parameters.tau;

    double output = (b0 * value + b1 * xOldValue + a1 * yOldValue) / a0;
    output = output * k;
    // Atualiza valores anteriores
    xOldValue = value;
    yOldValue = output;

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

  void _calculateDynamicParameters(double input, double inputTime) {
    dev.log("input: $input, inputTime: $inputTime");
    if (_measuredPoints.isEmpty || input == 0) return;
    if (_measuredPoints.length < 2) return;

    int beginning = 0;
    for (int i = 0; i < _standardPoints.length; i++) {
      dev.log(
        "standart[$i]: ${_standardPoints[i]}, inputTime: $inputTime",
        name: "Calculaaaaaaate",
      );
      dev.log(
        "resultado: ${_standardPoints[i] >= inputTime}",
        name: "Calculaaaaaaate",
      );
      if (_standardPoints[i] >= inputTime && i > 0) {
        beginning = i - 1;
        break;
      }
    }
    dev.log("beginning: $beginning");

    parameters.gain =
        (_measuredPoints.last - _measuredPoints[beginning]) / input;

    double target63 = _measuredPoints.first + 0.63 * (parameters.gain * input);

    for (int i = 0; i < _measuredPoints.length; i++) {
      dev.log(
        "standart[$i]: ${_standardPoints[i]}, _measuredPoints[$i]: ${_measuredPoints[i]}",
        name: "Calculaaaaaaate",
      );
      if (_measuredPoints[i] >= target63) {
        parameters.tau = (_standardPoints[i] - inputTime) / 1000;
        parameters.bias = parameters.tau;
        break;
      }
    }
  }
}
