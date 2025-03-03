import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants.dart';
import 'package:scidart/numdart.dart';

class Calibration extends ChangeNotifier {
  final List<double> _measuredPoints = [];
  final List<double> _standardPoints = [];
  final List<double> _movingAverage = [];
  double oldValue = 0;

  List<String> types = [linearCal, dynamicCal, polyCal, movingAverageCal];
  String type = "Linear";

  double gainP = 1;
  double biasP = 0;
  double tauP = 0;
  int windowLengthP = 5;
  double _input = 1;
  double _inputTime = 0;

  List<double> get measuredPoints => _measuredPoints;

  void clear() {
    gainP = 1;
    biasP = 0;
    tauP = 0;
    windowLengthP = 1;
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

  void addParameters({
    double gain = 0,
    double bias = 0,
    double tau = 0,
    int windowLength = 0,
  }) {
    switch (type) {
      case "Linear":
        gainP = gain;
        biasP = bias;
        break;
      case "Média Movel":
        windowLengthP = windowLength;
        break;
      case "Dinâmica":
        gainP = gain;
        tauP = tau;
        break;
      default:
        //TODO: colocar algo aqui
        break;
    }
  }

  List<double> calculate() {
    switch (type) {
      case "Linear":
        _makeLinearRegression();
        return [];
      case "Dinâmica":
        _calculateDynamicParameters(_input, _inputTime);
        List<double> temp = [];
        for (int i = 0; i < _measuredPoints.length; i++) {
          temp.add(_measuredPoints[i]);
        }
        return temp;
      default:
        //TODO: colocar algo aqui
        return [];
    }
  }

  double applying(double value, {double ta = 0}) {
    switch (type) {
      case "Linear":
        return applyingLinearRegression(value);
      case "Dinâmica":
        return applyingDynamic(value, ta);
      case "Polinomial":
        return applyingPolynomial(value);
      case "Média Movel":
        return applyingMovingAverage(value);
      default:
        //TODO: colocar algo aqui
        return 0;
    }
  }

  double applyingLinearRegression(double value) {
    return value * gainP + biasP;
  }

  double applyingPolynomial(double value) {
    if (_measuredPoints.isEmpty) return value;

    for (int i = 0; i < _measuredPoints.length - 1; i++) {
      if (value >= _measuredPoints[i] && value <= _measuredPoints[i]) {
        double x1 = _measuredPoints[i];
        double y1 = _standardPoints[i];
        double x2 = _measuredPoints[i + 1];
        double y2 = _standardPoints[i + 2];

        return y1 + ((y2 - y1) / (x2 - x1)) * (value - x1);
      }
    }

    return value;
  }

  double applyingMovingAverage(double value) {
    _movingAverage.add(value);

    while (_movingAverage.length > windowLengthP) {
      _movingAverage.removeAt(0);
    }

    return _movingAverage.reduce((a, b) => a + b) / _movingAverage.length;
  }

  double applyingDynamic(double value, double ta) {
    double alpha = exp(-ta / tauP);

    double temp = alpha * oldValue + (1 - alpha) * gainP * value;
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
          _measuredPoints + List.generate(_measuredPoints.length, (_) => 1.0);
      var X = Array2d.fromVector(Array(x), _measuredPoints.length);

      var g = matrixDot(matrixInverse(X), y);

      gainP = g.first.first;
      biasP = g.last.first;
    }
  }

  void _calculateDynamicParameters(double input, double inputTime) {
    if (_measuredPoints.isEmpty || input == 0) return;
    if (_measuredPoints.length < 2) return;

    double firstMeasured = 0;
    for (int i = 0; i < _standardPoints.length; i++) {
      if (_standardPoints[i] >= inputTime) {
        firstMeasured = _measuredPoints[i];
        break;
      }
    }

    gainP = (_measuredPoints.last - firstMeasured) / input;

    double target63 = _measuredPoints.first + 0.63 * (gainP * input);

    for (int i = 0; i < _measuredPoints.length; i++) {
      if (_measuredPoints[i] >= target63) {
        tauP = _standardPoints[i] - inputTime;
        break;
      }
    }
  }
}
