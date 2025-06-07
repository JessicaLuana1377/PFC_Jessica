import 'package:flutter/material.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/buffer_view_model.dart';

class BufferTablePage extends StatefulWidget {
  const BufferTablePage({super.key, required this.viewModel});
  final BufferViewModel viewModel;

  @override
  State<BufferTablePage> createState() => _BufferTablePageState();
}

class _BufferTablePageState extends State<BufferTablePage> {
  late final BufferViewModel viewModel;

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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: ListenableBuilder(
                    listenable: viewModel,
                    builder: (context, child) {
                      return SizedBox(
                        width: MediaQuery.of(context).size.width,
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
