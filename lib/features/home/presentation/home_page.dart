import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:pfc_app/data_view_widget.dart';
import 'package:pfc_app/features/auth/data/repository_impl.dart';
import 'package:pfc_app/features/auth/domain/user_entity.dart';
import 'package:pfc_app/features/cloud/project_sync_service.dart';
import 'package:pfc_app/features/home/presentation/home_viewmodel.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late UserEntity currentUser;
  late final ProjectSyncService _cloud;
  late final HomePageViewModel viewModel;
  final AuthRepositoryImpl _auth = GetIt.I<AuthRepositoryImpl>();

  @override
  void initState() {
    super.initState();
    currentUser = _auth.user!;
    _cloud = GetIt.I<ProjectSyncService>(param1: currentUser.uid);
    viewModel = GetIt.I<HomePageViewModel>(param1: _cloud);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Home")),
      drawer: viewModel.styledDrawer(currentUser.photo, currentUser.name),
      body: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height,
          ),
          child: Column(
            children: [
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              //   children: [
              //     ElevatedButton(
              //       //TODO: remover
              //       onPressed: () {
              //         viewModel.addAll();
              //       },
              //       child: const Text("Adicionar tudo"),
              //     ),
              //     ElevatedButton(
              //       onPressed: () {
              //         Navigator.push(
              //           context,
              //           MaterialPageRoute(
              //             builder: (context) => const DataViewWidget(),
              //           ),
              //         );
              //       },
              //       child: const Text('Ver Dados do Banco'),
              //     ),
              //     ElevatedButton(
              //       onPressed: () {
              //         viewModel.atualizar();
              //       },
              //       child: const Text('Atualizar'),
              //     ),
              //   ],
              // ),
              AnimatedBuilder(
                animation: viewModel,
                builder: (context, child) {
                  if (viewModel.localProjectList.isEmpty) {
                    return const Column(
                      children: [
                        SizedBox(height: 50),
                        Center(
                          child: Text(
                            "Nenhum projeto adicionado",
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
                          itemCount: viewModel.localProjectList.length,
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
                                    viewModel.localProjectList[index].name,
                                  ),
                                  subtitle: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "Tipo: ${viewModel.localProjectList[index].type}",
                                          ),
                                        ],
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Text(
                                            "Criado em: ${DateFormat("dd-MM-yyyy").format(viewModel.localProjectList[index].createdOn)}",
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  trailing: PopupMenuButton<String>(
                                    onSelected: (value) {
                                      if (value == "excluir") {
                                        viewModel.remove(
                                          viewModel.localProjectList[index],
                                        );
                                      }
                                      if (value == "addNuvem") {
                                        viewModel.addToCloud(
                                          viewModel.localProjectList[index],
                                        );
                                      }
                                    },
                                    itemBuilder:
                                        (context) => [
                                          const PopupMenuItem(
                                            value: 'addNuvem',
                                            child: Text('Adicionar na nuvem'),
                                          ),
                                          const PopupMenuItem(
                                            value: 'excluir',
                                            child: Text('Excluir'),
                                          ),
                                        ],
                                    icon: const Icon(Icons.more_vert),
                                  ),
                                  onTap: () {
                                    viewModel.goTo(
                                      viewModel.localProjectList[index],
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
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "btn1",
            onPressed: () {
              viewModel.addNewProject();
            },
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "btn2",
            onPressed: () {
              viewModel.showPopUpDownloadProject();
            },
            child: const Icon(Icons.cloud_download_outlined),
          ),
        ],
      ),
    );
  }
}
