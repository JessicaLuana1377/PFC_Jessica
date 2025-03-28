import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants/calibration_constants.dart';
import 'package:pfc_app/features/reader/data/calibration_parameters.dart';
import 'package:scidart/numdart.dart';

class Calibration extends ChangeNotifier {
  final List<double> _measuredPoints = [];
  final List<double> _standardPoints = [];
  final List<double> _movingAverage = [];
  double oldValue = 0;

  List<String> types = [linearCal, dynamicCal, interCal, movingAverageCal];
  String type = "Linear";

  CalibrationParameters parameters = CalibrationParameters();
  double _input = 1;
  double _inputTime = 0;

  List<double> get measuredPoints => _measuredPoints;

  void clear() {
    parameters.completeUpdate(1, 0, 0, 1);
    _measuredPoints.clear();
    _standardPoints.clear();
    _movingAverage.clear();
    oldValue = 0;
    notifyListeners();
  }

  void addPoint({required double point, double standard = 0}) {
    _measuredPoints.add(point);
    _standardPoints.add(standard);
    notifyListeners();
  }

  void removePoint({required double point}) {
    int index = _measuredPoints.indexOf(point);
    _measuredPoints.remove(point);
    _standardPoints.removeAt(index);
    notifyListeners();
  }

  void addInput(double input, double inputTime) {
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
    return value * parameters.gain + parameters.bias;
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
    double alpha = exp(-ta / parameters.tau);

    double temp = alpha * oldValue + (1 - alpha) * parameters.gain * value;
    oldValue = temp;
    return temp;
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
    if (_measuredPoints.isEmpty || input == 0) return;
    if (_measuredPoints.length < 2) return;

    double begining = 0;
    for (int i = 0; i < _standardPoints.length; i++) {
      if (_standardPoints[i] >= inputTime) {
        begining = _measuredPoints[i];
        break;
      }
    }

    parameters.gain = (_measuredPoints.last - begining) / input;

    double target63 = _measuredPoints.first + 0.63 * (parameters.gain * input);

    for (int i = 0; i < _measuredPoints.length; i++) {
      if (_measuredPoints[i] >= target63) {
        parameters.tau = _standardPoints[i] - inputTime;
        break;
      }
    }
  }
}
