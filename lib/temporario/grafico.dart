import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pfc_app/temporario/custom_cartesian_chart.dart';

class Grafico extends StatefulWidget {
  const Grafico({super.key});

  @override
  State<Grafico> createState() => _GraficoState();
}

class _GraficoState extends State<Grafico> {
  late String standardNumber;
  late String sensorNumber;

  final CustomCartesianChart chart = CustomCartesianChart();
  late final StreamSubscription _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = chart.onDataChanged.listen((_) {
      setState(() {}); // Atualiza o gráfico ao detectar mudanças
    });
  }

  @override
  Widget build(BuildContext context) {
    final textStandard = TextFieldWidget(text: 'Padrão');
    final textSensor = TextFieldWidget(text: 'Sensor');

    return Scaffold(
      appBar: AppBar(
        title: Text("Gráfico"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            chart.build(),
            const Text(
              'Clique no botão "Adicionar" para adicionar um novo ponto no gráfico:',
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  textStandard.build(),
                  ElevatedButton(
                    onPressed: () {
                      standardNumber = textStandard.value;
                      sensorNumber = textSensor.value;
                      chart.addPoint(sensorNumber, standardNumber, context);
                      chart.sort();
                    },
                    child: const Text("Adicionar"),
                  ),
                  ElevatedButton(
                      onPressed: () {
                        chart.clear();
                      },
                      child: const Text("Reset")),
                  textSensor.build(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TextFieldWidget {
  final TextEditingController _controller = TextEditingController();
  final String text;
  late String stringValue;

  String get value => stringValue;

  TextFieldWidget({required this.text});

  Widget build() {
    return SizedBox(
      width: 200,
      child: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          label: Text(text),
        ),
        onChanged: (value) {
          stringValue = value;
        },
      ),
    );
  }
}
