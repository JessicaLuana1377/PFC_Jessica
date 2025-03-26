import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants/sql_constants.dart';
import 'package:sqflite/sqflite.dart';

import 'db.dart';

class DBManipulator extends ChangeNotifier {
  late Database db;

  DBManipulator() {
    _initClass();
  }

  _initClass() async {
    log("_initClass", name: "db_manipulator");
    db = await DB.instance.database;
  }

  Future<List<Map<String, dynamic>>?> getProjects() async {
    log("getProjects", name: "db_manipulator");
    db = await DB.instance.database;

    // Consulta todos os registros da tabela 'projects'
    List<Map<String, dynamic>> result = await db.query(projectsTable);

    if (result.isNotEmpty) {
      return result;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?> getExperimentOfProject(
    String projectId,
  ) async {
    log("getExperiments", name: "db_manipulator");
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

  Future<List<Map<String, dynamic>>?> getSingleData(String expId) async {
    log("getSingleData expId = $expId", name: "db_manipulator");
    db = await DB.instance.database;

    List<Map<String, dynamic>> result = await db.query(
      singleDataTable,
      where: '$expIdCol = ?',
      whereArgs: [expId],
    );

    if (result.isNotEmpty) {
      return result;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>?> getDualData(String expId) async {
    log("getDualData", name: "db_manipulator");
    db = await DB.instance.database;

    List<Map<String, dynamic>> result = await db.query(
      dualDataTable,
      where: '$expIdCol = ?',
      whereArgs: [expId],
    );

    if (result.isNotEmpty) {
      return result;
    }
    return null;
  }

  Future<Map<String, dynamic>?> getStringData(String expId) async {
    log("getStringData", name: "db_manipulator");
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
    log("getCalibrationData", name: "db_manipulator");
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
    log("insertData", name: "db_manipulator");
    db = await DB.instance.database;

    await db.insert(table, map);

    if (table == projectsTable) {
      getProjects();
    } else if (table == expTable) {
      getExperimentOfProject(map[projectIdCol]);
    }
    notifyListeners();
  }

  Future<void> removeData(String table, String id) async {
    log("removeData", name: "db_manipulator");
    db = await DB.instance.database;

    await db.delete(table, where: "$idCol = ?", whereArgs: [id]);

    notifyListeners();
  }

  Future<void> updateData(String table, Map<String, dynamic> map) async {
    await db.insert(
      table,
      map,
      conflictAlgorithm: ConflictAlgorithm.replace, // Atualiza se já existir
    );
  }
}
