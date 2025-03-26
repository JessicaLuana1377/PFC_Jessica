import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants/settings.dart';
import 'package:pfc_app/core/settings/styled_widgets.dart';
import 'package:pfc_app/core/utils/widgets_of_equations.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/reader_view_model.dart';

class ReaderChartPage extends StatefulWidget {
  const ReaderChartPage({super.key, required this.viewModel});
  final ReaderViewModel viewModel;

  @override
  State<ReaderChartPage> createState() => _ReaderChartPageState();
}

class _ReaderChartPageState extends State<ReaderChartPage> {
  late final ReaderViewModel viewModel;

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
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height * rate,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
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
              const SizedBox(height: 15),
              ListenableBuilder(
                listenable: viewModel,
                builder: (context, child) {
                  return Column(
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
                            viewModel.calibrationClass.type,
                            viewModel.calibrationClass.parameters,
                          ),
                        if (!viewModel.calibrarionSelectedIsExp &&
                            viewModel.calibrationSelected) ...[
                          const SizedBox(height: 15),
                          makeOptionalCalibrationFields(
                            viewModel.calibrationClass.type,
                            viewModel.newParameters,
                          ),
                        ],
                      ],
                    ],
                  );
                },
              ),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.5,
                child: ListenableBuilder(
                  listenable: viewModel,
                  builder: (context, child) {
                    return viewModel.chart.buildTimeChart();
                  },
                ),
              ),
              const SizedBox(height: 15),
              const Text("Tempo de amostragem(s): "),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 100,
                    padding: const EdgeInsets.all(15.0),
                    child: TextField(
                      controller: viewModel.taController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    child: const Text("Aplicar"),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              // editingFields(//TODO: devolver isso aqui
              //   viewModel.showEditingFields,
              //   viewModel.saveNames,
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
