import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants/buttons.dart';
import 'package:pfc_app/core/settings/constants/messages.dart';
import 'package:pfc_app/core/settings/constants/sql_constants.dart';
import 'package:pfc_app/core/settings/styled_widgets.dart';

class PopUp {
  Future<bool> error(BuildContext context, String message, String title) async {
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
                  Navigator.pop(context);
                  result = true;
                },
                child: const Text(okButton),
              ),
            ],
          ),
    );

    return result;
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

  Future<String?> addProject({
    required BuildContext context,
    required TextEditingController controller,
    required List<String> types,
  }) async {
    bool warning = false;
    int? selectedType;

    await showDialog(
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
                              "Preencha o nome e selecione o tipo.",
                              style: TextStyle(color: Colors.red),
                            ),
                          styledTextField("Name", controller, false),
                          const SizedBox(height: 15),
                          DropdownButton<int>(
                            value:
                                selectedType, // Defina a variável que armazena o valor selecionado
                            isExpanded: true,
                            hint: const Text('Selecione o tipo'),
                            onChanged: (int? newValue) {
                              setState(() {
                                selectedType = newValue!;
                              });
                            },
                            items:
                                types.asMap().entries.map((entry) {
                                  int index = entry.key;
                                  String value = entry.value;
                                  return DropdownMenuItem<int>(
                                    value: index,
                                    child: Text(value),
                                  );
                                }).toList(),
                          ),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          if (selectedType == null || controller.text.isEmpty) {
                            setState(() {
                              warning = true;
                            });
                          } else {
                            Navigator.pop(context);
                          }
                        },
                        child: const Text(okButton),
                      ),
                      TextButton(
                        onPressed: () {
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

    return selectedType == null ? null : types[selectedType!];
  }

  Future<String?> downloadProject({
    required BuildContext context,
    required TextEditingController controller,
  }) async {
    return showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(msgDownloadId),
          content: styledTextField(idCol, controller, false),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(null); // Cancela e retorna null
              },
              child: const Text(cancelButton),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(
                  context,
                ).pop(controller.text.trim()); // Retorna o texto
              },
              child: const Text(okButton),
            ),
          ],
        );
      },
    );
  }
}
