import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants.dart';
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
      where: '$expIdCol = ?',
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
      calibrationDalaTable,
      where: '$expIdCol = ?',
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

  Future<void> removeData(String table, String id, String time) async {
    log("removeData", name: "db_manipulator");
    db = await DB.instance.database;

    String idColumn = idCol;
    String timeColumn = createdOnCol;

    if (table == singleDataTable || table == dualDataTable) {
      idColumn = expIdCol;
      timeColumn = timeCol;
    }

    await db.delete(
      table,
      where: "$idColumn = ? AND $timeColumn = ?",
      whereArgs: [id, time],
    );

    notifyListeners();
  }
}
