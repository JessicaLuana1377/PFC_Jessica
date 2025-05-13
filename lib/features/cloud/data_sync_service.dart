import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pfc_app/core/settings/constants/sql_constants.dart';
import 'package:pfc_app/features/database/db_manipulator.dart';

class DataSyncService {
  final DBManipulator _db;
  final FirebaseFirestore _firestore;
  String projectId;
  String expId;

  DataSyncService(this._db, this._firestore, this.projectId, this.expId);

  Future<int> addData(String id) async {
    log("addData", name: "DataSync");

    final inCloud = await _db.projectInCloud(projectId);
    if (!inCloud) {
      return 1;
    }
    try {
      final dataList = await _db.getData(expId);
      if (dataList == null) return 1;

      final data = dataList.firstWhere((d) => d[idCol] == id, orElse: () => {});
      if (data.isEmpty) return 1;

      await _firestore
          .collection(projectsTable)
          .doc(projectId)
          .collection(expTable)
          .doc(expId)
          .collection(dataTable)
          .doc(id)
          .set(data);
      return 0;
    } catch (e) {
      print('Erro ao adicionar dado $id: $e');
      return 1;
    }
  }

  Future<int> removeData(String id) async {
    log("removeData", name: "DataSync");

    final inCloud = await _db.projectInCloud(projectId);
    if (!inCloud) {
      return 1;
    }
    try {
      await _firestore
          .collection(projectsTable)
          .doc(projectId)
          .collection(expTable)
          .doc(expId)
          .collection(dataTable)
          .doc(id)
          .delete();
      return 0;
    } catch (e) {
      print('Erro ao remover dado $id: $e');
      return 1;
    }
  }

  Future<int> uptadeData(String id) async {
    log("uptadeData", name: "DataSync");

    final inCloud = await _db.projectInCloud(projectId);
    if (!inCloud) {
      return 1;
    }
    try {
      final dataList = await _db.getData(expId);
      if (dataList == null) return 1;

      final data = dataList.firstWhere((d) => d[idCol] == id, orElse: () => {});
      if (data.isEmpty) return 1;

      await _firestore
          .collection(projectsTable)
          .doc(projectId)
          .collection(expTable)
          .doc(expId)
          .collection(dataTable)
          .doc(id)
          .update(data);
      return 0;
    } catch (e) {
      print('Erro ao atualizar dado $id: $e');
      return 1;
    }
  }

  Future<int> addExp(String id) async {
    log("addExp", name: "DataSync");

    final inCloud = await _db.projectInCloud(projectId);
    log("incloud: $inCloud", name: "DataSync");
    if (!inCloud) {
      log("if incloud", name: "DataSync");
      return 1;
    }
    try {
      final data = await _db.getExperiment(id);
      final exp = data.firstWhere((d) => d[idCol] == id, orElse: () => {});
      log("data: $data", name: "DataSync");

      if (exp.isEmpty) return 1;
      log("exp is not empty", name: "DataSync");

      await _firestore
          .collection(projectsTable)
          .doc(projectId)
          .collection(expTable)
          .doc(id)
          .set(exp);
      return 0;
    } catch (e) {
      print('Erro ao adicionar experimento $id: $e');
      return 1;
    }
  }

  Future<int> removeExp(String id) async {
    log("removeExp", name: "DataSync");

    final inCloud = await _db.projectInCloud(projectId);
    if (!inCloud) {
      return 1;
    }
    try {
      final expRef = _firestore
          .collection(projectsTable)
          .doc(projectId)
          .collection(expTable)
          .doc(id);

      await expRef.collection(dataTable).get().then((snap) async {
        for (var doc in snap.docs) {
          await doc.reference.delete();
        }
      });

      await expRef.collection(stringDataTable).doc(id).delete();
      await expRef.collection(calibrationDataTable).doc(id).delete();
      await expRef.delete();

      return 0;
    } catch (e) {
      print('Erro ao remover experimento $id: $e');
      return 1;
    }
  }

  Future<int> uptadeExp({
    String? xUnit,
    String? yUnit,
    String? calibrationId,
  }) async {
    log("uptadeExp", name: "DataSync");

    final inCloud = await _db.projectInCloud(projectId);
    if (!inCloud) {
      return 1;
    }
    try {
      final updates = <String, dynamic>{};
      if (xUnit != null) updates[xUnitCol] = xUnit;
      if (yUnit != null) updates[yUnitCol] = yUnit;
      if (calibrationId != null) updates[calibrationIdCol] = calibrationId;

      if (updates.isEmpty) return 1;

      await _firestore
          .collection(projectsTable)
          .doc(projectId)
          .collection(expTable)
          .doc(expId)
          .update(updates);
      return 0;
    } catch (e) {
      print('Erro ao atualizar experimento $expId: $e');
      return 1;
    }
  }

  Future<int> updateCalibrationData(String id) async {
    log("updateCalibrationData", name: "DataSync");

    final inCloud = await _db.projectInCloud(projectId);
    if (!inCloud) {
      return 1;
    }
    try {
      final calib = await _db.getCalibrationData(id);
      if (calib == null) return 1;

      await _firestore
          .collection(projectsTable)
          .doc(projectId)
          .collection(expTable)
          .doc(expId)
          .collection(calibrationDataTable)
          .doc(id)
          .set(calib);
      return 0;
    } catch (e) {
      print('Erro ao atualizar calibração $id: $e');
      return 1;
    }
  }

  Future<int> updateStringData(String id) async {
    log("updateStringData", name: "DataSync");

    final inCloud = await _db.projectInCloud(projectId);
    if (!inCloud) {
      return 1;
    }
    try {
      final stringData = await _db.getStringData(id);
      if (stringData == null) return 1;

      await _firestore
          .collection(projectsTable)
          .doc(projectId)
          .collection(expTable)
          .doc(expId)
          .collection(stringDataTable)
          .doc(id)
          .set(stringData);
      return 0;
    } catch (e) {
      print('Erro ao atualizar string data $id: $e');
      return 1;
    }
  }
}
