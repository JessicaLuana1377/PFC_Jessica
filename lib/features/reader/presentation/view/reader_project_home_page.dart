import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:pfc_app/features/home/data/reader_model.dart';
import 'package:pfc_app/features/home/domain/projects_entity.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/reader_hp_view_model.dart';

class ReaderProjectHomePage extends StatefulWidget {
  const ReaderProjectHomePage({super.key, required this.me});
  final ProjectsEntity me;

  @override
  State<ReaderProjectHomePage> createState() => _ReaderProjectHomePageState();
}

class _ReaderProjectHomePageState extends State<ReaderProjectHomePage> {
  late final ReaderHPViewModel viewModel = GetIt.I<ReaderHPViewModel>();

  @override
  void initState() {
    super.initState();
    if (widget.me is ReaderModel) {
      viewModel.me = widget.me as ReaderModel;
      viewModel.init();
      viewModel.fetchDataFromDatabase();
    }
    // TODO: pegar os dados do banco de dados e, se possivel, linkar eles com a nuvem
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(viewModel.project.name)),
      body: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height,
          ),
          child: Column(
            children: [
              AnimatedBuilder(
                animation: viewModel,
                builder: (context, child) {
                  if (viewModel.experiments.isEmpty) {
                    return const Column(
                      children: [
                        SizedBox(height: 50),
                        Center(
                          child: Text(
                            "Nenhum experimento adicionado",
                            style: TextStyle(fontSize: 20),
                          ),
                        ),
                      ],
                    );
                  } else {
                    return Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height * 0.9,
                        child: ListView.builder(
                          itemCount: viewModel.experiments.length,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.lightGreen,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: ListTile(
                                  title: Text(
                                    viewModel.experiments[index].name,
                                  ),
                                  subtitle: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "Tipo: ${viewModel.experiments[index].type}",
                                          ),
                                        ],
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Text(
                                            "Criado em: ${DateFormat("dd-MM-yyyy").format(viewModel.experiments[index].createdOn)}",
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  trailing: PopupMenuButton<String>(
                                    onSelected: (value) {
                                      if (value == "excluir") {
                                        // TODO: adicionar ação de excluir experimento
                                        viewModel.removeExpFromDatabase(
                                          viewModel.experiments[index],
                                        );
                                      }
                                    },
                                    itemBuilder:
                                        (context) => [
                                          const PopupMenuItem(
                                            value: 'excluir',
                                            child: Text('Excluir'),
                                          ),
                                        ],
                                    icon: const Icon(Icons.more_vert),
                                  ),
                                  onTap: () {
                                    viewModel.goTo(
                                      context,
                                      viewModel.experiments[index],
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          viewModel.addNewExperiment();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
