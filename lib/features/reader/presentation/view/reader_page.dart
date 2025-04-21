import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/features/cloud/data_sync_service.dart';
import 'package:pfc_app/features/reader/data/exp_model.dart';
import 'package:pfc_app/features/reader/presentation/view/reader_chart_page.dart';
import 'package:pfc_app/features/reader/presentation/view/reader_table_page.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/reader_view_model.dart';

class ReaderPage extends StatefulWidget {
  const ReaderPage({
    super.key,
    required this.me,
    required this.dataSyncService,
  });
  final ExpModel me;
  final DataSyncService dataSyncService;

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  int _myIndex = 0;
  late ReaderViewModel viewModel;
  List<Widget> screen = [];

  @override
  void initState() {
    viewModel = GetIt.I<ReaderViewModel>(
      param1: widget.me,
      param2: widget.dataSyncService,
    );
    screen = [
      ReaderChartPage(viewModel: viewModel),
      ReaderTablePage(viewModel: viewModel),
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
