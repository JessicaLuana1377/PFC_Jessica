import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/features/reader/data/exp_model.dart';
import 'package:pfc_app/features/reader/presentation/view/reader_chart_page.dart';
import 'package:pfc_app/features/reader/presentation/view/reader_table_page.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/reader_view_model.dart';

class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key, required this.me});
  final ExpModel me;

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  int _myIndex = 0;
  ReaderViewModel viewModel = GetIt.I<ReaderViewModel>();
  List<Widget> screen = [];

  @override
  void initState() {
    viewModel.me = widget.me;
    viewModel.fetchDataFromDatabase();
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
