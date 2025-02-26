import 'package:flutter/material.dart';
import 'package:path/path.dart';

const TextStyle textStyleTitle = TextStyle(
  fontWeight: FontWeight.bold,
  fontSize: 40,
);

Widget styledTextField(
  String text,
  TextEditingController controller,
  bool obscureText,
) {
  return TextField(
    controller: controller,
    decoration: InputDecoration(
      border: const OutlineInputBorder(),
      hintText: text,
      fillColor: Colors.white,
      filled: true,
    ),
    obscureText: obscureText,
  );
}

Widget editingFields(
  bool clicked,
  Function() action,
  TextEditingController x,
  TextEditingController y,
  TextEditingController title,
) {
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
                ElevatedButton(
                  onPressed: () {
                    if (title.text.isNotEmpty &&
                        x.text.isNotEmpty &&
                        y.text.isNotEmpty) {
                      setState(() {
                        someoneEmpty = false;
                      });
                      action();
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
