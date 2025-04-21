import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/features/cloud/data_sync_service.dart';
import 'package:pfc_app/features/reader/data/exp_model.dart';
import 'package:pfc_app/features/reader/presentation/view/calibration_chart_page.dart';
import 'package:pfc_app/features/reader/presentation/view/calibration_table_page.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/calibration_view_model.dart';

class CalibrationPage extends StatefulWidget {
  const CalibrationPage({
    super.key,
    required this.me,
    required this.dataSyncService,
  });
  final ExpModel me;
  final DataSyncService dataSyncService;

  @override
  State<CalibrationPage> createState() => _CalibrationPageState();
}

class _CalibrationPageState extends State<CalibrationPage> {
  int _myIndex = 0;
  late CalibrationViewModel viewModel;
  List<Widget> screen = [];

  @override
  void initState() {
    viewModel = GetIt.I<CalibrationViewModel>(
      param1: widget.me,
      param2: widget.dataSyncService,
    );
    screen = [
      CalibrationChartPage(viewModel: viewModel),
      CalibrationTablePage(viewModel: viewModel),
    ];
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screen[_myIndex],
      bottomNavigationBar: BottomNavigationBar(
        onTap: (index) {
          setState(() {
            _myIndex = index;
          });
        },
        currentIndex: _myIndex,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.table_chart),
            label: "Tabela",
          ),
        ],
      ),
    );
  }
}
