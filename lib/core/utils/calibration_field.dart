import 'package:flutter/material.dart';

Widget calibrationField(List<String> types, Function(int) action) {
  int? value;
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
