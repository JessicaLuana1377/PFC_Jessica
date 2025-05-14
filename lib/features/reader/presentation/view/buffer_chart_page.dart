import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants/ble_constants.dart';
import 'package:pfc_app/core/settings/constants/routes.dart';
import 'package:pfc_app/core/settings/constants/settings.dart';
import 'package:pfc_app/core/settings/styled_widgets.dart';
import 'package:pfc_app/core/utils/widgets_of_equations.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/buffer_view_model.dart';

class BufferChartPage extends StatefulWidget {
  const BufferChartPage({super.key, required this.viewModel});
  final BufferViewModel viewModel;

  @override
  State<BufferChartPage> createState() => _BufferChartPageState();
}

class _BufferChartPageState extends State<BufferChartPage> {
  late final BufferViewModel viewModel;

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
                          ElevatedButton(
                            onPressed: () {
                              viewModel.refresh();
                            },
                            child: const Text("Refresh"),
                          ),
                        ],
                      ),
                      SwitchListTile(
                        title: const Text(
                          "Filtrar dados com calibração",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        value: viewModel.addCalibration,
                        onChanged: (bool value) {
                          setState(() {
                            viewModel.addCalibration = value;
                            viewModel.fetchCalibrationDataFromDatabase();
                          });
                        },
                      ),
                      Column(
                        children: [
                          if (viewModel.addCalibration) ...[
                            dropdownField(
                              viewModel.calibrationOptions,
                              viewModel.receivingSelectedCalibration,
                              viewModel.calibrationType,
                            ),
                            const SizedBox(height: 15),
                            if (viewModel.calibrationSelected)
                              makeCalibrationEquation(
                                viewModel.chart.calibration.type,
                                viewModel.chart.calibration.parameters,
                                compensating: true,
                                action: viewModel.addDesiredTau,
                              ),
                            if (!viewModel.calibrarionSelectedIsExp &&
                                viewModel.calibrationSelected) ...[
                              const SizedBox(height: 15),
                              makeOptionalCalibrationFields(
                                viewModel.chart.calibration.type,
                                viewModel.newParameters,
                              ),
                            ],
                            if (viewModel.calibrarionSelectedIsExp)
                              Text("Experimento: ${viewModel.calibrationName}"),
                          ],
                        ],
                      ),
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.5,
                        child: viewModel.chart.buildTimeChart(),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              viewModel.synchronizingClock();
                            },
                            child: const Text("Sincronizar clock"),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              //todo: função para ler buffer
                            },
                            child: const Text("Ler buffer"),
                          ),
                          const SizedBox(width: 15),
                          ElevatedButton(
                            onPressed: () {
                              viewModel.retry();
                            },
                            child: const Text("Apagar tudo"),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                    ],
                  );
                },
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
                width: MediaQuery.of(context).size.width * 0.8,
                child: CheckboxListTile(
                  title: const Text("Mostrar medidas puras"),
                  controlAffinity: ListTileControlAffinity.leading,
                  value: viewModel.chart.showFirstCurve,
                  onChanged: (value) {
                    setState(() {
                      viewModel.chart.showFirstCurve = value ?? false;
                    });
                  },
                  activeColor: Theme.of(context).primaryColor,
                ),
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
                width: MediaQuery.of(context).size.width * 0.8,
                child: CheckboxListTile(
                  title: const Text("Mostrar medidas calibradas"),
                  controlAffinity: ListTileControlAffinity.leading,
                  value: viewModel.chart.showSecundCurve,
                  onChanged: (value) {
                    setState(() {
                      viewModel.chart.showSecundCurve = value ?? false;
                    });
                  },
                  activeColor: Theme.of(context).primaryColor,
                ),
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
}
