import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants.dart';
import 'package:sqflite/sqflite.dart';

import 'db.dart';

class DBManipulator extends ChangeNotifier {
  late Database db;
  final List<Map<String, dynamic>> projects = [];
  final List<Map<String, dynamic>> exp = [];

  DBManipulator() {
    _initClass();
  }

  _initClass() async {
    log("_initClass", name: "db_manipulator");
    db = await DB.instance.database;
  }

  Future<List<Map<String, dynamic>>> getProjects() async {
    log("getProjects", name: "db_manipulator");
    db = await DB.instance.database;

    // Consulta todos os registros da tabela 'projects'
    List<Map<String, dynamic>> result = await db.query('projects');
    projects.clear();
    projects.addAll(result);

    return projects;
  }

  Future<List<Map<String, dynamic>>> getExperiments(String projectId) async {
    log("getExperiments", name: "db_manipulator");
    db = await DB.instance.database;

    // Consulta todos os experimentos onde o projectId corresponde ao valor passado
    List<Map<String, dynamic>> result = await db.query(
      'experiments',
      where: 'projectId = ?', // Condição para filtrar pelo projectId
      whereArgs: [projectId], // Passa o valor do projectId como argumento
    );
    exp.clear();
    exp.addAll(result);

    return exp;
  }

  Future<List<Map<String, dynamic>>> getSingleData(String expId) async {
    log("getSingleData expId = $expId", name: "db_manipulator");
    db = await DB.instance.database;

    List<Map<String, dynamic>> singleData = await db.query(
      'singleData',
      where: '$expIdCol = ?',
      whereArgs: [expId],
    );

    return singleData;
  }

  Future<List<Map<String, dynamic>>> getDualData(String expId) async {
    log("getDualData", name: "db_manipulator");
    db = await DB.instance.database;

    List<Map<String, dynamic>> dualData = await db.query(
      'dualData',
      where: '$expIdCol = ?',
      whereArgs: [expId],
    );

    return dualData;
  }

  Future<void> insertData(String table, Map<String, dynamic> map) async {
    log("insertData", name: "db_manipulator");
    db = await DB.instance.database;

    await db.insert(table, map);

    if (table == projectsTable) {
      getProjects();
    } else if (table == expTable) {
      getExperiments(map[projectIdCol]);
    }
    notifyListeners();
  }

  Future<void> removeData(String table, String id, String time) async {
    log("insertData", name: "db_manipulator");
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
