import 'package:flutter/material.dart';

class Equacao extends StatefulWidget {
  const Equacao({super.key});

  @override
  State<Equacao> createState() => _EquacaoState();
}

class _EquacaoState extends State<Equacao> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Equação"),
      ),
      body: Column(
        children: [
          const Text("Equação e tabela com os dados"),
        ],
      ),
    );
  }
}
