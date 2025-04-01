import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants/calibration_constants.dart';
import 'package:pfc_app/core/settings/styled_widgets.dart';
import 'package:pfc_app/features/reader/data/calibration_parameters.dart';

Widget makeOptionalCalibrationFields(
  String type,
  Function(CalibrationParameters) action,
) {
  bool someoneIsEmpty = false;
  bool isMovingAverage = type == movingAverageCal;
  String first = "";
  String second = "";
  TextEditingController fController = TextEditingController();
  TextEditingController sController = TextEditingController();
  switch (type) {
    case linearCal:
      first = "a";
      second = "b";
      break;
    case dynamicCal:
      first = "K";
      second = "tau";
      break;
    case movingAverageCal:
      first = "Largura";
      break;
    default:
      break;
  }
  return StatefulBuilder(
    builder: (context, setState) {
      return Column(
        children: [
          if (someoneIsEmpty)
            const Text(
              "Preencha todos os campos",
              style: TextStyle(color: Colors.red),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Parametros: "),
              const SizedBox(width: 15),
              SizedBox(
                width: isMovingAverage ? 100 : 80,
                child: styledTextField(
                  first,
                  fController,
                  false,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
              const SizedBox(width: 15),
              if (!isMovingAverage)
                SizedBox(
                  width: 80,
                  child: styledTextField(
                    second,
                    sController,
                    false,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
              const SizedBox(width: 15),
              ElevatedButton(
                onPressed: () {
                  if (isMovingAverage) {
                    sController.text = "0";
                  }
                  if (fController.text.isEmpty || (sController.text.isEmpty)) {
                    setState(() {
                      someoneIsEmpty = true;
                    });
                  } else {
                    setState(() {
                      someoneIsEmpty = false;
                    });
                    CalibrationParameters temp = CalibrationParameters();
                    temp.completeUpdate(
                      double.parse(fController.text),
                      double.parse(sController.text),
                      double.parse(sController.text),
                      int.parse(fController.text),
                    );
                    action(temp);
                    fController.clear();
                    sController.clear();
                  }
                },
                child: const Text("Aplicar"),
              ),
            ],
          ),
        ],
      );
    },
  );
}

Widget makeCalibrationEquation(
  String type,
  CalibrationParameters parameters, {
  bool compensating = false,
  // required Function(double) action,
}) {
  TextEditingController controller = TextEditingController();

  return Column(
    children: [
      if (type == linearCal)
        Text(
          "Equação: y = ${parameters.gain.toStringAsFixed(2)} x + ${parameters.bias.toStringAsFixed(2)}",
        ),
      if (type == dynamicCal)
        Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Equação: G(s) = "),
                const SizedBox(width: 10),
                SizedBox(
                  width: 200,
                  child:
                      compensating
                          ? dynamicEquationReading(
                            parameters.gain.toStringAsFixed(2),
                            parameters.tau.toStringAsFixed(2),
                            parameters.bias.toStringAsFixed(2),
                          )
                          : dynamicEquationCalibration(
                            parameters.gain.toStringAsFixed(2),
                            parameters.tau.toStringAsFixed(2),
                          ),
                ),
              ],
            ),
            if (compensating)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 80,
                    child: styledTextField(
                      "tauD",
                      controller,
                      false,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {
                      if (controller.text.isNotEmpty) {
                        // action(double.parse(tau.text));
                      }
                    },
                    child: const Text("Adicionar"),
                  ),
                ],
              ),
            const SizedBox(height: 15),
          ],
        ),
      if (type == movingAverageCal)
        Column(
          children: [Text("Janela deslizante: ${parameters.windowLength}")],
        ),
    ],
  );
}

Widget dynamicEquationReading(String gain, String tauG, String tauD) {
  return Center(
    child: Column(
      children: [
        RichText(
          text: TextSpan(
            style: const TextStyle(color: Colors.black, fontSize: 18),
            children: [
              WidgetSpan(
                child: FractionallySizedBox(
                  widthFactor: 1.0,
                  child: Row(
                    children: [
                      Text(
                        gain,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  tauG,
                                  style: const TextStyle(
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                                const Text("s + 1"),
                              ],
                            ),
                            const SizedBox(
                              width: 200,
                              child: Divider(
                                thickness: 1,
                                color: Colors.black,
                                height: 2,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  tauD,
                                  style: const TextStyle(
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                                const Text("s + 1"),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget dynamicEquationCalibration(String gain, String tau) {
  return RichText(
    text: TextSpan(
      style: const TextStyle(color: Colors.black, fontSize: 18),
      children: [
        WidgetSpan(
          child: FractionallySizedBox(
            widthFactor: 1.0,
            child: Column(
              children: [
                Text(gain, style: const TextStyle(fontWeight: FontWeight.bold)),
                const Divider(thickness: 1, color: Colors.black, height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tau,
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    ),
                    const Text("s + 1"),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
