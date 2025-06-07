import 'package:flutter/material.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/reader_view_model.dart';

class ReaderTablePage extends StatefulWidget {
  const ReaderTablePage({super.key, required this.viewModel});
  final ReaderViewModel viewModel;

  @override
  State<ReaderTablePage> createState() => _ReaderTablePageState();
}

class _ReaderTablePageState extends State<ReaderTablePage> {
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
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Container(
            height: MediaQuery.of(context).size.height - 200,
            padding: const EdgeInsets.all(15.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 15),
                Expanded(
                  child: ListenableBuilder(
                    listenable: viewModel,
                    builder: (context, child) {
                      return SizedBox(
                        height: MediaQuery.of(context).size.height * 0.8,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: viewModel.makeTable(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 15),
                ElevatedButton(
                  onPressed: () {
                    viewModel.shareFile();
                  },
                  child: const Text("Compartilhar CSV"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
