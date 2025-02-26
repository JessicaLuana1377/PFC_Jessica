import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants.dart';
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
      appBar: AppBar(title: Text(viewModel.me.name)),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Container(
          height: MediaQuery.of(context).size.height * rate,
          padding: const EdgeInsets.all(15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: ListenableBuilder(
                  listenable: viewModel,
                  builder: (context, child) {
                    return viewModel.chart.buildXYChart();
                  },
                ),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: viewModel.xController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'xLabel',
                      ),
                    ),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            if (viewModel.xController.text.isNotEmpty) {
                              setState(() {
                                viewModel.chart.xlabel =
                                    viewModel.xController.text;
                                viewModel.xController.clear();
                              });
                            }
                            if (viewModel.yController.text.isNotEmpty) {
                              setState(() {
                                viewModel.chart.ylabel =
                                    viewModel.yController.text;
                                viewModel.yController.clear();
                              });
                            }
                          },
                          child: const Text("Aplicar"),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: viewModel.yController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'yLabel',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              const Text(
                "Tempo para cada atualização em segundos (500 ms = 0.5): ",
              ),
              const SizedBox(height: 15),
              Container(
                width: MediaQuery.of(context).size.width,
                padding: const EdgeInsets.all(15.0),
                child: TextField(
                  controller: viewModel.taController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
