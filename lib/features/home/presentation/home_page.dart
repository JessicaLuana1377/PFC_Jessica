import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/core/settings/constants.dart';
import 'package:pfc_app/features/auth/domain/user_entity.dart';
import 'package:pfc_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:pfc_app/features/home/domain/classes_entity.dart';
import 'package:pfc_app/features/home/presentation/home_viewmodel.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late UserEntity currentUser;
  final viewModel = GetIt.I<HomePageViewModel>();
  final authViewModel = GetIt.I<AuthViewModel>();

  @override
  void initState() {
    currentUser = viewModel.currentUser!;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Home"),
      ),
      drawer: viewModel.styledDrawer(
        authViewModel.logOut,
        authViewModel.deleteCurrentAccount,
        currentUser.photo,
        currentUser.name,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            AnimatedBuilder(
              animation: viewModel,
              builder: (context, child) {
                if (viewModel.localClassList.isEmpty) {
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
                      height: 200,
                      child: ListView.builder(
                        itemCount: viewModel.localClassList.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.lightGreen,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: ListTile(
                                title:
                                    Text(viewModel.localClassList[index].name),
                                subtitle: Text(
                                    "Tipo: ${viewModel.localClassList[index].type}"),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == "excluir") {
                                      viewModel.navigator
                                          .showWarningPopUp<ClassesEntity>(
                                              msgSureDelete,
                                              viewModel.remove,
                                              viewModel.localClassList[index]);
                                    }
                                  },
                                  itemBuilder: (context) => [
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
                                  // viewModel
                                  //     .navigateWithReplacement(routeCalibration);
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
            )
          ],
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
