import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/features/database/db_manipulator.dart';
import 'package:sqflite/sqflite.dart';

class DataViewWidget extends StatefulWidget {
  const DataViewWidget({super.key});

  @override
  State<DataViewWidget> createState() => _DataViewWidgetState();
}

class _DataViewWidgetState extends State<DataViewWidget> {
  List<Map<String, dynamic>> _projects = [];
  List<Map<String, dynamic>> _experiments = [];
  List<Map<String, dynamic>> _stringData = [];
  List<Map<String, dynamic>> _data = [];
  List<Map<String, dynamic>> _calibrationData = [];

  final DBManipulator _db = GetIt.I<DBManipulator>();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final projects = await _db.getProjects() ?? [];
    final experiments = await _db.getAllExperiments() ?? [];
    final stringData = await _db.getAllString() ?? [];
    final data = await _db.getAllData() ?? [];
    final calibrationData = await _db.getAllCalibration() ?? [];

    setState(() {
      _projects = projects;
      _experiments = experiments;
      _stringData = stringData;
      _data = data;
      _calibrationData = calibrationData;
    });
  }

  Widget _buildSection(String title, List<Map<String, dynamic>> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: ListTile(title: Text(item.toString())),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dados do Banco')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildSection('Projetos', _projects),
            _buildSection('Experimentos', _experiments),
            _buildSection('Dados de String', _stringData),
            _buildSection('Dados', _data),
            _buildSection('Calibrações', _calibrationData),
          ],
        ),
      ),
    );
  }
}
