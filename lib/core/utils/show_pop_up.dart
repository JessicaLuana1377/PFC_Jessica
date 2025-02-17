import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants.dart';
import 'package:pfc_app/core/settings/styled_widgets.dart';
import 'package:pfc_app/features/home/data/reader_class.dart';
import 'package:pfc_app/features/home/domain/classes_entity.dart';

class PopUp {
  int? _selectedType;
  List<bool> _checkBoxValues = [];

  void error(BuildContext context, String message, String title,
      Function() action) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: action,
            child: const Text(ok),
          ),
        ],
      ),
    );
  }

  void warning<T>(
      BuildContext context, String message, Function(T param) action, T param) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmação"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              action(param);
              Navigator.pop(context);
            },
            child: const Text(ok),
          ),
          TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(cancel))
        ],
      ),
    );
  }

  void addProject({
    required BuildContext context,
    required TextEditingController controller,
    required Function(ClassesEntity param) action,
    required String id,
  }) async {
    bool warning = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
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
                          DropdownMenuItem(value: 0, child: Text("Ler sensor")),
                          DropdownMenuItem(
                              value: 1,
                              child: Text("Test")), // TODO: remover o test
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedType = value;
                          });
                          _checkBoxValues = List.filled(
                            allFuncionalities[_selectedType!].length,
                            false,
                          );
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
                      const SizedBox(height: 15),
                      _makeList(),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      // TODO: melhorar esta parte
                      if (_selectedType == null || controller.text.isEmpty) {
                        setState(() {
                          warning = true;
                        });
                      } else {
                        if (_selectedType == 0) {
                          ReaderClass temp = ReaderClass(
                            id: id,
                            name: controller.text,
                            type: types[_selectedType!],
                            inCloud: false,
                            haveClockSync: _checkBoxValues[0],
                            haveCalibration: _checkBoxValues[1],
                            haveBufferRead: _checkBoxValues[2],
                          );
                          action(temp);
                        }
                        _selectedType = null;
                        _checkBoxValues = [];
                        Navigator.pop(context);
                      }
                    },
                    child: const Text(ok),
                  ),
                  TextButton(
                    onPressed: () {
                      controller.clear();
                      Navigator.pop(context);
                    },
                    child: const Text(cancel),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _makeList() {
    if (_selectedType == null) {
      return const Text(
          "Selecione o tipo do projeto para ver as funcionalidades disponíveis.");
    } else {
      return StatefulBuilder(builder: (context, setState) {
        return SizedBox(
          height: 150,
          child: Scrollbar(
            thumbVisibility:
                false, // TODO: deixar isso como true e resolver o erro de execução
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (int i = 0; i < _checkBoxValues.length; i++)
                    CheckboxListTile(
                      value: _checkBoxValues[i],
                      onChanged: (value) {
                        setState(() {
                          _checkBoxValues = List.from(_checkBoxValues);
                          _checkBoxValues[i] = value!;
                        });
                      },
                      title: Text(allFuncionalities[_selectedType!][i]),
                    ),
                ],
              ),
            ),
          ),
        );
      });
    }
  }
}
