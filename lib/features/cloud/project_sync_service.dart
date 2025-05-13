import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pfc_app/core/settings/constants/sql_constants.dart';
import 'package:pfc_app/features/database/db_manipulator.dart';

class ProjectSyncService {
  final FirebaseFirestore firestore;
  final DBManipulator db;
  final String uid;

  ProjectSyncService({
    required this.db,
    required this.firestore,
    required this.uid,
  });

  Future<void> _updateInCloudFlag(Map<String, dynamic> project) async {
    project[inCloudCol] = 1;
    await db.updateData(projectsTable, project);
  }

  // 0 Sucesso
  // 1 Projeto não encontrado no banco de dados
  // 2 Projeto já presente na nuvem
  // 3 outros erros
  Future<int> uploadProjectToCloud(String projectId) async {
    log('upload to cloud', name: 'cloud');
    try {
      final projects = await db.getProjects();
      final project = projects?.firstWhere((p) => p[idCol] == projectId);

      if (project == null) {
        return 1;
      }

      final experiments = await db.getExperimentOfProject(projectId);
      final Map<String, dynamic> projectData =
          Map.from(project)
            ..remove(inCloudCol)
            ..[userCountCol] = 1
            ..[updatedByCol] = uid;

      final projectRef = firestore.collection(projectsTable).doc(projectId);

      final docSnapshot = await projectRef.get();

      if (docSnapshot.exists) {
        return 2;
      }

      await firestore.runTransaction((transaction) async {
        transaction.set(projectRef, projectData);
      });

      if (experiments != null) {
        for (final expe in experiments) {
          final Map<String, dynamic> exp = Map.from(expe);
          final expId = exp[idCol];
          final expRef = projectRef.collection(expTable).doc(expId);
          exp[updatedByCol] = uid;
          await expRef.set(exp);

          final calibData = await db.getCalibrationData(exp[calibrationIdCol]);
          if (calibData != null) {
            calibData[updatedByCol] = uid;
            await expRef
                .collection(calibrationDataTable)
                .doc(dataCol)
                .set(calibData);
          }

          final stringData = await db.getStringData(expId);
          if (stringData != null) {
            stringData[updatedByCol] = uid;
            await expRef
                .collection(stringDataTable)
                .doc('data')
                .set(stringData);
          }

          final sensorData = await db.getData(expId);
          if (sensorData != null) {
            for (var ds in sensorData) {
              final Map<String, dynamic> d = Map.from(ds);
              final dataId = d[idCol];
              d[updatedByCol] = uid;
              await expRef.collection(dataTable).doc(dataId).set(d);
            }
          }
        }
      }

      await _updateInCloudFlag(Map<String, dynamic>.from(project));
      return 0;
    } catch (e, stack) {
      print('Erro: $e');
      print('Tipo: ${e.runtimeType}');
      print('Stack trace: $stack');
      return 3;
    }
  }

  // 0 Sucesso
  // 1 Projeto já existe no banco de dados
  // 2 Projeto não existe na nuvem
  // 3 outros erros
  Future<int> downloadProjectFromCloud(String projectId) async {
    log('download from cloud', name: 'cloud');
    try {
      final localProjects = await db.getProjects();
      final existsLocally =
          localProjects?.any((p) => p[idCol] == projectId) ?? false;

      if (existsLocally) {
        return 1;
      }

      final projectRef = firestore.collection(projectsTable).doc(projectId);

      await projectRef.update({
        userCountCol: FieldValue.increment(1),
        updatedByCol: uid, // Mantém registro de quem fez a atualização
      });

      final projectSnap = await projectRef.get();

      if (!projectSnap.exists) return 2;

      final projectData = projectSnap.data();
      if (projectData == null) return 2;

      final dataToInsert =
          Map<String, dynamic>.from(projectData)
            ..remove(userCountCol)
            ..remove(updatedByCol)
            ..[inCloudCol] = 1;

      await db.insertData(projectsTable, dataToInsert);

      final experimentsSnap = await projectRef.collection(expTable).get();
      for (final expDoc in experimentsSnap.docs) {
        final expId = expDoc.id;
        final data = expDoc.data();
        data.remove(updatedByCol);
        await db.insertData(expTable, data);

        final calibSnap =
            await projectRef
                .collection(expTable)
                .doc(expId)
                .collection(calibrationDataTable)
                .doc(dataCol)
                .get();
        if (calibSnap.exists) {
          final data = calibSnap.data();
          if (data != null) {
            data.remove(updatedByCol);
            await db.insertData(calibrationDataTable, data);
          }
        }

        final stringSnap =
            await projectRef
                .collection(expTable)
                .doc(expId)
                .collection(stringDataTable)
                .doc(dataCol)
                .get();
        if (stringSnap.exists) {
          final data = stringSnap.data();
          if (data != null) {
            data.remove(updatedByCol);
            await db.insertData(stringDataTable, data);
          }
        }

        final sensorSnap =
            await projectRef
                .collection(expTable)
                .doc(expId)
                .collection(dataTable)
                .get();
        for (final d in sensorSnap.docs) {
          final data = d.data();
          data.remove(updatedByCol);
          await db.insertData(dataTable, data);
        }
      }

      return 0;
    } catch (e) {
      return 3;
    }
  }

  // 0 Sucesso
  // 1 Projeto não existe
  // 2 erro
  Future<int> removeProjectFromCloud(String projectId) async {
    log('remove from cloud', name: 'cloud');
    try {
      final projectRef = firestore.collection(projectsTable).doc(projectId);

      await firestore.runTransaction((transaction) async {
        final docSnapshot = await transaction.get(projectRef);

        if (!docSnapshot.exists) {
          // Projeto não existe na nuvem
          return 1;
        }

        final currentData = docSnapshot.data();
        if (currentData == null) {
          return 1;
        }

        final userCount = currentData['userCount'] ?? 0;

        if (userCount < 2) {
          // Apaga o projeto por completo
          transaction.delete(projectRef);
        } else {
          // Apenas decrementa o contador
          transaction.update(projectRef, {'userCount': userCount - 1});
        }
      });

      return 0;
    } catch (e) {
      return 2;
    }
  }

  // 0 Sucesso
  // 1 Projeto não encontrado no banco de dados
  // 2 Projeto já presente na nuvem
  // 3 outros erros
  String getUploadMsg(int code) {
    switch (code) {
      case 1:
        return "Projeto não encontrado no banco de dados.";
      case 2:
        return "Projeto já presente na nuvem.";
      case 3:
        return "Erro desconhecido. Verifique o acesso à internet.";
    }
    return "Unknown error";
  }

  // 0 Sucesso
  // 1 Projeto já existe no banco de dados
  // 2 Projeto não existe na nuvem
  // 3 outros erros
  String getDownloadMsg(int code) {
    switch (code) {
      case 1:
        return "Projeto já existe no banco de dados.";
      case 2:
        return "Projeto não existe na nuvem.";
      case 3:
        return "Erro desconhecido. Verifique o acesso à internet.";
    }
    return "Unknown error";
  }

  String getRemoveMsg(int code) {
    switch (code) {
      case 1:
        return "Projeto não existe.";
      case 2:
        return "Erro desconhecido. Verifique o acesso à internet para apagar projetos na nuvem.";
    }
    return "Unknown error";
  }
}
