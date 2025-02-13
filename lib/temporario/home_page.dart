import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/core/settings/constants.dart';
import 'package:pfc_app/core/settings/styled_widgets.dart';
import 'package:pfc_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:pfc_app/temporario/home_page_viewmodel.dart';
import 'package:pfc_app/temporario/tools.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirebaseAuth auth = GetIt.I<FirebaseAuth>();
  late String currentUser;
  final viewModel = GetIt.I<AuthViewModel>();
  final homepageViewModel = HomePageViewModel();
  final TextEditingController controller = TextEditingController();
  String groupValue = "Calibração";

  @override
  void initState() {
    currentUser = auth.currentUser!.displayName!;
    super.initState();
  }

  void showClassPopup(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height,
          ),
          child: AlertDialog(
            title: const Text("Adicione uma nova turma"),
            content: SizedBox(
              height: 250,
              child: Column(children: [
                const Text(
                  "Escolha a turma",
                  style: TextStyle(
                    fontSize: 20.0,
                  ),
                ),
                const SizedBox(height: 15.0),
                ListTile(
                  leading: Radio<String>(
                    value: "Calibração",
                    groupValue: groupValue,
                    onChanged: (value) {
                      setState(() {
                        groupValue = value!;
                      });
                    },
                  ),
                  title: const Text("Calibrador de sensores"),
                  onTap: () {
                    homepageViewModel.add("Calibração", controller.text);
                  },
                  tileColor: Colors.grey,
                ),
                const SizedBox(height: 15.0),
                styledTextField("Name", controller, false),
              ]),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  viewModel.navigateGoBack();
                },
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () {
                  homepageViewModel.add(groupValue, controller.text);
                  viewModel.navigateGoBack();
                },
                child: const Text('Ok'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Aplicativo PFC"),
      ),
      drawer: styledDrawer(
          viewModel.logOut, viewModel.deleteCurrentAccount, null, "Jessie"),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: homepageViewModel,
            builder: (context, child) {
              if (homepageViewModel.classList.isEmpty) {
                return const Center(
                  child: Text("Ainda não foi adicionada nenhuma turma"),
                );
              } else {
                return Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: SizedBox(
                    height: 200,
                    child: ListView.builder(
                      itemCount: homepageViewModel.classList.length,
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
                                  Text(homepageViewModel.classList[index].name),
                              subtitle: Text(
                                  "Tipo: ${homepageViewModel.classList[index].type}"),
                              trailing: const Icon(Icons.more_vert),
                              onTap: () {
                                viewModel
                                    .navigateWithReplacement(routeCalibration);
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showClassPopup(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
