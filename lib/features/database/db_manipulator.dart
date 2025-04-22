import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants/experiment_types.dart';
import 'package:pfc_app/core/settings/constants/sql_constants.dart';
import 'package:sqflite/sqflite.dart';

import 'db.dart';

class DBManipulator extends ChangeNotifier {
  late Database db;

  DBManipulator() {
    _initClass();
  }

  _initClass() async {
    //log("_initClass", name: "db_manipulator");
    db = await DB.instance.database;
  }

  Future<List<Map<String, dynamic>>?> getProjects() async {
    //log("getProjects", name: "db_manipulator");
    db = await DB.instance.database;

    // Consulta todos os registros da tabela 'projects'
    List<Map<String, dynamic>> result = await db.query(projectsTable);

    if (result.isNotEmpty) {
      return result;
    }
    return null;
  }

  Future<bool> projectInCloud(String id) async {
    db = await DB.instance.database;

    List<Map<String, dynamic>> result = await db.query(
      projectsTable,
      whereArgs: [id],
      where: '$idCol = ?',
    );
    if (result.isNotEmpty) {
      if (result[0][inCloudCol] == 1) {
        return true;
      }
    }
    return false;
  }

  Future<List<Map<String, dynamic>>?> getExperimentOfProject(
    String projectId,
  ) async {
    //log("getExperiments", name: "db_manipulator");
    db = await DB.instance.database;

    // Consulta todos os experimentos onde o projectId corresponde ao valor passado
    List<Map<String, dynamic>> result = await db.query(
      expTable,
      where: 'projectId = ?', // Condição para filtrar pelo projectId
      whereArgs: [projectId], // Passa o valor do projectId como argumento
    );

    if (result.isNotEmpty) {
      return result;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?> getExperimentsOfType(
    String projectId,
    String type,
  ) async {
    db = await DB.instance.database;

    List<Map<String, dynamic>> result = await db.query(
      expTable,
      where: '$projectIdCol = ? AND $typeCol = ?',
      whereArgs: [projectId, type],
    );

    if (result.isNotEmpty) {
      return result;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?> getData(String expId) async {
    //log("getDualData", name: "db_manipulator");
    db = await DB.instance.database;

    List<Map<String, dynamic>> result = await db.query(
      dataTable,
      where: '$expIdCol = ?',
      whereArgs: [expId],
    );

    if (result.isNotEmpty) {
      return result;
    }
    return null;
  }

  Future<Map<String, dynamic>?> getStringData(String expId) async {
    //log("getStringData", name: "db_manipulator");
    db = await DB.instance.database;

    List<Map<String, dynamic>> result = await db.query(
      stringDataTable,
      where: '$idCol = ?',
      whereArgs: [expId],
    );

    if (result.isNotEmpty) {
      return result[0];
    }
    return null;
  }

  Future<Map<String, dynamic>?> getCalibrationData(String expId) async {
    //log("getCalibrationData", name: "db_manipulator");
    db = await DB.instance.database;

    List<Map<String, dynamic>> result = await db.query(
      calibrationDataTable,
      where: '$idCol = ?',
      whereArgs: [expId],
    );

    if (result.isNotEmpty) {
      return result[0];
    }
    return null;
  }

  Future<void> insertData(String table, Map<String, dynamic> map) async {
    //log("insertData", name: "db_manipulator");
    db = await DB.instance.database;

    await db.insert(table, map);

    if (table == projectsTable) {
      getProjects();
    } else if (table == expTable) {
      getExperimentOfProject(map[projectIdCol]);
    }
    notifyListeners();
  }

  Future<void> removeData(String id) async {
    db = await DB.instance.database;

    await db.delete(dataTable, where: '$idCol = ?', whereArgs: [id]);

    notifyListeners();
  }

  Future<void> removeProject(String id) async {
    db = await DB.instance.database;
    // Passo 1: Buscar os experimentos associados ao projeto
    final experiments = await db.query(
      expTable,
      columns: ['id'],
      where: '$projectIdCol = ?',
      whereArgs: [id],
    );

    // Passo 2: Excluir os dados de cada experimento
    for (var experiment in experiments) {
      String experimentId = experiment['id'] as String;

      // Excluir os dados associados ao experimento
      await db.delete(
        dataTable,
        where: '$expIdCol = ?',
        whereArgs: [experimentId],
      );

      // Excluir as labels associadas ao experimento
      await db.delete(
        stringDataTable,
        where: '$idCol = ?',
        whereArgs: [experimentId],
      );

      // Excluir as calibrações associadas ao experimento
      await db.delete(
        calibrationDataTable,
        where: '$idCol = ?',
        whereArgs: [experimentId],
      );
    }

    // Passo 3: Excluir os experimentos associados ao projeto
    await db.delete(expTable, where: '$projectIdCol = ?', whereArgs: [id]);

    // Passo 4: Excluir o projeto
    await db.delete(projectsTable, where: '$idCol = ?', whereArgs: [id]);

    notifyListeners();
  }

  Future<void> removeExperiment(String id) async {
    db = await DB.instance.database;
    // Excluir os dados associados ao experimento
    await db.delete(dataTable, where: '$expIdCol = ?', whereArgs: [id]);

    // Excluir as labels associadas ao experimento
    await db.delete(stringDataTable, where: '$idCol = ?', whereArgs: [id]);

    // Excluir as calibrações associadas ao experimento
    await db.delete(calibrationDataTable, where: '$idCol = ?', whereArgs: [id]);

    // Excluir o experimento
    await db.delete(expTable, where: '$idCol = ?', whereArgs: [id]);

    notifyListeners();
  }

  Future<void> removeAllDataFrom(String col, String id) async {
    db = await DB.instance.database;
    // Excluir os dados associados ao experimento
    await db.delete(dataTable, where: '$col = ?', whereArgs: [id]);
  }

  Future<void> updateData(String table, Map<String, dynamic> map) async {
    await db.insert(
      table,
      map,
      conflictAlgorithm: ConflictAlgorithm.replace, // Atualiza se já existir
    );
  }

  Future<List<Map<String, dynamic>>> getExperiment(String id) async {
    db = await DB.instance.database;

    List<Map<String, dynamic>> result = await db.query(
      expTable,
      where: '$idCol = ? AND $typeCol = ?',
      whereArgs: [id, readerTypes[1]],
    );
    return result;
  }

  Future<void> removeAll() async {
    //TODO: testar
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%';",
    );

    for (final table in tables) {
      final tableName = table['name'];
      await db.delete(tableName as String);
    }
  }
  ////////////////////////////////////////////////////////////////////////////////
  //////////////////////////////////////////////////////////////////////////////
  //////////////////////////////////////////////////////////////////////////////
  //////////////////////////////////////////////////////////////////////////////
  //////////////////////////////////////////////////////////////////////////////

  Future<List<Map<String, dynamic>>?> getAllExperiments() async {
    //log("getProjects", name: "db_manipulator");
    db = await DB.instance.database;

    // Consulta todos os registros da tabela 'projects'
    List<Map<String, dynamic>> result = await db.query(expTable);

    if (result.isNotEmpty) {
      return result;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?> getAllString() async {
    //log("getProjects", name: "db_manipulator");
    db = await DB.instance.database;

    // Consulta todos os registros da tabela 'projects'
    List<Map<String, dynamic>> result = await db.query(stringDataTable);

    if (result.isNotEmpty) {
      return result;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?> getAllCalibration() async {
    //log("getProjects", name: "db_manipulator");
    db = await DB.instance.database;

    // Consulta todos os registros da tabela 'projects'
    List<Map<String, dynamic>> result = await db.query(calibrationDataTable);

    if (result.isNotEmpty) {
      return result;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?> getAllData() async {
    //log("getProjects", name: "db_manipulator");
    db = await DB.instance.database;

    // Consulta todos os registros da tabela 'projects'
    List<Map<String, dynamic>> result = await db.query(dataTable);

    if (result.isNotEmpty) {
      return result;
    }
    return null;
  }
}
