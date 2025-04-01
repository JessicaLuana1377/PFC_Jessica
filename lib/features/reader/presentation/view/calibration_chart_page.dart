import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants/ble_constants.dart';
import 'package:pfc_app/core/settings/constants/calibration_constants.dart';
import 'package:pfc_app/core/settings/constants/routes.dart';
import 'package:pfc_app/core/settings/constants/settings.dart';
import 'package:pfc_app/core/settings/styled_widgets.dart';
import 'package:pfc_app/core/utils/widgets_of_equations.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/calibration_view_model.dart';

class CalibrationChartPage extends StatefulWidget {
  const CalibrationChartPage({super.key, required this.viewModel});
  final CalibrationViewModel viewModel;

  @override
  State<CalibrationChartPage> createState() => _CalibrationChartPageState();
}

class _CalibrationChartPageState extends State<CalibrationChartPage> {
  late final CalibrationViewModel viewModel;

  @override
  void initState() {
    viewModel = widget.viewModel;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(viewModel.me.name),
        actions: [
          InkWell(
            onTap: () {
              viewModel.goTo(routeScanPage);
            },
            child: ListenableBuilder(
              listenable: viewModel,
              builder: (context, child) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child:
                      viewModel.bleHandler.connectionStatus == bleConnected
                          ? Row(
                            children: [
                              const Text(
                                "Conectado: ",
                                style: TextStyle(color: Colors.white),
                              ),
                              Text(
                                "${viewModel.getName()} \n ${viewModel.deviceConnected}",
                                style: const TextStyle(color: Colors.white),
                              ),
                            ],
                          )
                          : const Text(
                            "Conectar",
                            style: TextStyle(color: Colors.white),
                          ),
                );
              },
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height * rate,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ListenableBuilder(
                listenable: viewModel,
                builder: (context, child) {
                  return Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          const Text("Tipo de Calibração:"),
                          dropdownField(
                            viewModel.chart.calibration.types.take(3).toList(),
                            viewModel.receivingSelectedCalibration,
                            viewModel.getCalibrationTypeIndex(),
                          ),
                        ],
                      ),
                      warningsOfCalibration(),
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.5,
                        child: viewModel.chart.buildXYChart(),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Sensor (y): "),
                          viewModel.isManual
                              ? SizedBox(
                                width: 100,
                                child: styledTextField(
                                  "Sensor",
                                  viewModel.yController,
                                  false,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                ),
                              )
                              : Text(
                                "${viewModel.readValue}",
                                style: const TextStyle(color: Colors.red),
                              ),
                          if (viewModel.type != dynamicCal) ...[
                            const SizedBox(width: 15),
                            const Text("Padrão (x):"),
                            const SizedBox(width: 15),
                            SizedBox(
                              width: 100,
                              child: styledTextField(
                                "Padrão",
                                viewModel.xController,
                                false,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              if (viewModel.isReading) {
                                viewModel.stopReading();
                              } else {
                                viewModel.startReading();
                              }
                            },
                            child: Text(viewModel.isReading ? "Stop" : "Start"),
                          ),
                          if (viewModel.type == dynamicCal)
                            ElevatedButton(
                              onPressed: () {
                                viewModel.retry();
                              },
                              child: const Text("Recomeçar"),
                            ),
                          if (viewModel.type != dynamicCal) ...[
                            ElevatedButton(
                              onPressed: () {
                                if (viewModel.xController.text.isNotEmpty &&
                                    (viewModel.yController.text.isNotEmpty ||
                                        !viewModel.isManual)) {
                                  viewModel.addData();
                                }
                              },
                              child: const Text("Adicionar"),
                            ),
                            Container(
                              margin: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Theme.of(context).primaryColor,
                                  width: 2,
                                ), // Borda azul
                                borderRadius: BorderRadius.circular(
                                  10,
                                ), // Cantos arredondados
                              ),
                              width: 200,
                              child: CheckboxListTile(
                                title: const Text("Manual"),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                value: viewModel.isManual,
                                onChanged: (value) {
                                  setState(() {
                                    viewModel.isManual = value ?? false;
                                  });
                                },
                                activeColor: Theme.of(context).primaryColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 15),
                      Text("Taxa de atualização(s): ${viewModel.ta}"),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 100,
                            padding: const EdgeInsets.all(15.0),
                            child: styledTextField(
                              "ta",
                              viewModel.taController,
                              false,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              if (viewModel.taController.text.isNotEmpty) {
                                viewModel.changeTA();
                              }
                            },
                            child: const Text("Aplicar"),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 0, 15, 0),
                child: editingFields(
                  viewModel.showEditingFields,
                  viewModel.updateNames,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget warningsOfCalibration() {
    String type = viewModel.type;
    if (type == linearCal) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          makeCalibrationEquation(
            linearCal,
            viewModel.chart.calibration.parameters,
            // action: _functionDouble,
          ),
          const SizedBox(width: 15),
          ElevatedButton(
            onPressed: () {
              viewModel.saveCalibrationData();
            },
            child: const Text("Salvar"),
          ),
        ],
      );
    } else if (type == dynamicCal) {
      return Column(
        children: [
          const Center(
            child: Text(
              dynamicWarning,
              style: TextStyle(color: Colors.red),
              softWrap: true,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const Text("Entrada: "),
              SizedBox(
                width: 100,
                child: styledTextField(
                  "Input",
                  viewModel.inputController,
                  false,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (viewModel.inputController.text.isNotEmpty) {
                    viewModel.addInput();
                  }
                },
                child: const Text("Adicionar"),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              makeCalibrationEquation(
                type,
                viewModel.chart.calibration.parameters,
                // action: _functionDouble,
              ),
              ElevatedButton(
                onPressed: () {
                  viewModel.calculate();
                },
                child: const Text("Calcular"),
              ),
              ElevatedButton(
                onPressed: () {
                  viewModel.saveCalibrationData();
                },
                child: const Text("Salvar"),
              ),
            ],
          ),
        ],
      );
    } else if (type == interCal) {
      return Center(
        child: ElevatedButton(
          onPressed: () {
            viewModel.saveCalibrationData();
          },
          child: const Text("Salvar"),
        ),
      );
    }
    return const SizedBox();
  }

  void _functionDouble(double u) {}
}
