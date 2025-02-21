import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants.dart';
import 'package:pfc_app/core/settings/styled_widgets.dart';
import 'package:pfc_app/features/home/data/reader_model.dart';
import 'package:pfc_app/features/home/domain/projects_entity.dart';

class PopUp {
  int? _selectedType;

  void error(BuildContext context, String message, String title) async {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(okButton),
              ),
            ],
          ),
    );
  }

  Future<bool> warning(
    BuildContext context,
    String message,
    String title, {
    String firstButton = okButton,
  }) async {
    bool result = false;
    await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () {
                  result = true;
                  Navigator.pop(context);
                },
                child: Text(firstButton),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(cancelButton),
              ),
            ],
          ),
    );

    return result;
  }

  void addProject({
    required BuildContext context,
    required TextEditingController controller,
    required Function(ProjectsEntity param) action,
    required String id,
  }) async {
    bool warning = false;

    showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder: (context, setState) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height,
                  ),
                  child: AlertDialog(
                    title: const Text("Adicione um novo projeto"),
                    content: SizedBox(
                      child: Column(
                        children: [
                          if (warning)
                            const Text(
                              "Preencha o nome do projeto e selecione o tipo.",
                              style: TextStyle(color: Colors.red),
                            ),
                          styledTextField("Name", controller, false),
                          const SizedBox(height: 15),
                          DropdownButton<int>(
                            value: _selectedType,
                            isExpanded: true,
                            hint: const Text('Selecione o tipo do projeto'),
                            items: const [
                              DropdownMenuItem(
                                value: 0,
                                child: Text("Ler sensor"),
                              ),
                              DropdownMenuItem(
                                value: 1,
                                child: Text("Test"),
                              ), // TODO: remover o test
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedType = value;
                              });
                            },
                          ),
                          const SizedBox(height: 15),
                          const Text(
                            "Funcionalidades",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          // TODO: melhorar esta parte
                          if (_selectedType == null ||
                              controller.text.isEmpty) {
                            setState(() {
                              warning = true;
                            });
                          } else {
                            if (_selectedType == 0) {
                              ReaderModel temp = ReaderModel(
                                id: id,
                                name: controller.text,
                                type: types[_selectedType!],
                                inCloud: false,
                                createdOn: DateTime.now(),
                              );
                              action(temp);
                            }
                            _selectedType = null;
                            Navigator.pop(context);
                          }
                        },
                        child: const Text(okButton),
                      ),
                      TextButton(
                        onPressed: () {
                          controller.clear();
                          Navigator.pop(context);
                        },
                        child: const Text(cancelButton),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
    );
  }
}
