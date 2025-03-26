import 'package:flutter/material.dart';
import 'package:pfc_app/core/utils/decimal_point_input_formatter.dart';

const TextStyle textStyleTitle = TextStyle(
  fontWeight: FontWeight.bold,
  fontSize: 40,
);

Widget styledTextField(
  String text,
  TextEditingController controller,
  bool obscureText, {
  TextInputType? keyboardType,
}) {
  return TextField(
    controller: controller,
    decoration: InputDecoration(
      border: const OutlineInputBorder(),
      hintText: text,
      fillColor: Colors.white,
      filled: true,
    ),
    keyboardType: keyboardType,
    inputFormatters:
        keyboardType == const TextInputType.numberWithOptions(decimal: true)
            ? [DecimalTextInputFormatter()]
            : [],
    obscureText: obscureText,
  );
}

Widget editingFields(
  bool clicked,
  Function(String, String, String, String, String) action,
) {
  TextEditingController x = TextEditingController();
  TextEditingController y = TextEditingController();
  TextEditingController title = TextEditingController();
  TextEditingController xUnit = TextEditingController();
  TextEditingController yUnit = TextEditingController();
  bool someoneEmpty = false;
  return StatefulBuilder(
    builder: (context, setState) {
      return Column(
        children: [
          if (someoneEmpty) ...[
            const Text(
              "Preencha todos os campos para salvar",
              style: TextStyle(color: Colors.red),
            ),
          ],
          ListTile(
            title: const Text("Editar campos"),
            trailing:
                clicked
                    ? const Icon(Icons.expand_more)
                    : const Icon(Icons.chevron_left),
            onTap: () {
              setState(() {
                clicked = !clicked;
                someoneEmpty = false;
              });
            },
          ),
          if (clicked) ...[
            Column(
              children: [
                const SizedBox(height: 15),
                styledTextField("Title", title, false),
                const SizedBox(height: 15),
                styledTextField("xLabel", x, false),
                const SizedBox(height: 15),
                styledTextField("yLabel", y, false),
                const SizedBox(height: 15),
                styledTextField("xUnit", xUnit, false),
                const SizedBox(height: 15),
                styledTextField("yUnit", yUnit, false),
                const SizedBox(height: 15),
                ElevatedButton(
                  onPressed: () {
                    if (title.text.isNotEmpty &&
                        x.text.isNotEmpty &&
                        y.text.isNotEmpty &&
                        xUnit.text.isNotEmpty &&
                        yUnit.text.isNotEmpty) {
                      setState(() {
                        someoneEmpty = false;
                      });
                      action(
                        title.text,
                        x.text,
                        y.text,
                        xUnit.text,
                        yUnit.text,
                      );
                      x.clear();
                      y.clear();
                      title.clear();
                      xUnit.clear();
                      yUnit.clear();
                    } else {
                      setState(() {
                        someoneEmpty = true;
                      });
                    }
                  },
                  child: const Text("Salvar"),
                ),
              ],
            ),
          ],
        ],
      );
    },
  );
}

Widget dropdownField(List<String> types, Function(int) action, int? value) {
  return StatefulBuilder(
    builder: (context, setState) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          DropdownButton<int>(
            value: value, // Defina a variável que armazena o valor selecionado
            isExpanded: false,
            hint: const Text('Selecione o tipo'),
            onChanged: (int? newValue) {
              setState(() {
                value = newValue;
              });
              action(newValue!);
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
      );
    },
  );
}
