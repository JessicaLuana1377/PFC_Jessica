import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants.dart';
import 'package:pfc_app/core/settings/styled_widgets.dart';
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
                            viewModel.chart.calibration.types,
                            viewModel.receivingSelectedCalibration,
                            viewModel.getCalibrationType(),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.5,
                        child: viewModel.chart.buildXYChart(),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Sensor (y): "),
                          Text(
                            "${viewModel.readValeu}",
                            style: const TextStyle(color: Colors.red),
                          ),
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
                      ),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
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
                          const SizedBox(width: 15),
                          ElevatedButton(
                            onPressed: () {
                              viewModel.addData();
                            },
                            child: const Text("Adicionar"),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 15),
              Text("Tempo de amostragem(s): ${viewModel.ta}"),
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
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      viewModel.changeTA();
                    },
                    child: const Text("Aplicar"),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 90,
                    child: styledTextField(
                      "xUnit",
                      viewModel.aController,
                      false,
                    ),
                  ),
                  const SizedBox(width: 15),
                  SizedBox(
                    width: 90,
                    child: styledTextField(
                      "yUnit",
                      viewModel.bController,
                      false,
                    ),
                  ),
                  const SizedBox(width: 15),
                  ElevatedButton(
                    onPressed: () {
                      viewModel.update();
                    },
                    child: const Text("Aplicar"),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 0, 15, 0),
                child: editingFields(
                  viewModel.showEditingFields,
                  viewModel.saveNames,
                  viewModel.xController,
                  viewModel.yController,
                  viewModel.titleController,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
