import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/features/auth/domain/user_entity.dart';
import 'package:pfc_app/features/home/presentation/home_viewmodel.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late UserEntity currentUser;
  final viewModel = GetIt.I<HomePageViewModel>();

  @override
  void initState() {
    currentUser = viewModel.currentUser!;
    super.initState();
    viewModel.fetchDataFromDatabase();
    // TODO: buscar todos os projetos que o usuario tem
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
              ElevatedButton(
                onPressed: () {
                  viewModel.addAll();
                },
                child: const Text("Adicionar tudo"),
              ),
              AnimatedBuilder(
                animation: viewModel,
                builder: (context, child) {
                  if (viewModel.localProjectList.isEmpty) {
                    return const Column(
                      children: [
                        SizedBox(height: 50),
                        const Center(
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
                                  subtitle: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Tipo: ${viewModel.localProjectList[index].type}",
                                      ),
                                      Text(
                                        "Criado em: ${viewModel.localProjectList[index].createdOn}",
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
                                      context,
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          viewModel.addNewProject();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
