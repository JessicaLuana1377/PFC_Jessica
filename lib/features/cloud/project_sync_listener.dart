import 'dart:async';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pfc_app/core/settings/constants/sql_constants.dart';
import 'package:pfc_app/features/database/db_manipulator.dart';

class ProjectSyncListener {
  final DBManipulator db;
  final String projectId;
  final FirebaseFirestore firestore;
  final String uid;

  late final List<StreamSubscription> _subscriptions;

  ProjectSyncListener({
    required this.db,
    required this.projectId,
    required this.firestore,
    required this.uid,
  }) {
    _subscriptions = [];

    _startListening();
  }

  // void _startListening() {
  //   final projectRef = firestore.collection(projectsTable).doc(projectId);
  //
  //   // Listener do projeto
  //   final projectSub = projectRef.snapshots().listen((snapshot) async {
  //     if (snapshot.exists) {
  //       final data = Map<String, dynamic>.from(snapshot.data()!);
  //       data.remove(userCountCol); // ✅ Remove o userCount
  //       data[inCloudCol] = 1; // ✅ Marca como vindo da nuvem
  //       data[idCol] = projectId; // ✅ Inclui o ID do projeto
  //
  //       await db.updateData(projectsTable, data);
  //     }
  //   });
  //
  //   _subscriptions.add(projectSub);
  //
  //   // Listener para os experimentos
  //   final experimentsSub = projectRef.collection(expTable).snapshots().listen((
  //     querySnapshot,
  //   ) {
  //     for (final docChange in querySnapshot.docChanges) {
  //       final rawData = docChange.doc.data();
  //
  //       // Se os dados forem nulos ou estiverem vazios, ignora
  //       if (rawData == null || rawData.isEmpty) continue;
  //
  //       final expData = Map<String, dynamic>.from(rawData);
  //       db.updateData(expTable, expData);
  //     }
  //   });
  //
  //   _subscriptions.add(experimentsSub);
  //
  //   // Listener para cada tipo de dado dentro de cada experimento
  //   projectRef.collection(expTable).get().then((expSnapshot) {
  //     for (final expDoc in expSnapshot.docs) {
  //       final expId = expDoc.id;
  //
  //       final subCalib = projectRef
  //           .collection(expTable)
  //           .doc(expId)
  //           .collection(calibrationDataTable)
  //           .doc('data')
  //           .snapshots()
  //           .listen((calibSnap) {
  //             if (calibSnap.exists) {
  //               db.updateData(calibrationDataTable, calibSnap.data()!);
  //             }
  //           });
  //
  //       final subString = projectRef
  //           .collection(expTable)
  //           .doc(expId)
  //           .collection(stringDataTable)
  //           .doc('data')
  //           .snapshots()
  //           .listen((stringSnap) {
  //             if (stringSnap.exists) {
  //               db.updateData(stringDataTable, stringSnap.data()!);
  //             }
  //           });
  //
  //       final subSensor = projectRef
  //           .collection(expTable)
  //           .doc(expId)
  //           .collection(dataTable)
  //           .snapshots()
  //           .listen((sensorSnap) {
  //             for (final doc in sensorSnap.docChanges) {
  //               final rawData = doc.doc.data();
  //
  //               // Verifica se o dado é nulo ou vazio antes de continuar
  //               if (rawData == null || rawData.isEmpty) continue;
  //
  //               final data = Map<String, dynamic>.from(rawData);
  //               db.updateData(dataTable, data);
  //             }
  //           });
  //
  //       _subscriptions.addAll([subCalib, subString, subSensor]);
  //     }
  //   });
  // }

  void _startListening() {
    final projectRef = firestore.collection(projectsTable).doc(projectId);

    // Listener do projeto
    final projectSub = projectRef.snapshots().listen((snapshot) async {
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.data()!);

        // Verifique se quem escreveu a mudança é o usuário autenticado
        final String updatedBy = data[updatedByCol] ?? "";

        if (updatedBy != uid) {
          data.remove(updatedByCol);
          data.remove(userCountCol); // ✅ Remove o userCount
          data[inCloudCol] = 1; // ✅ Marca como vindo da nuvem
          data[idCol] = projectId; // ✅ Inclui o ID do projeto

          await db.updateData(projectsTable, data); // Atualiza o banco de dados
        }
      }
    });

    _subscriptions.add(projectSub);

    // Listener para os experimentos
    final experimentsSub = projectRef.collection(expTable).snapshots().listen((
      querySnapshot,
    ) async {
      for (final docChange in querySnapshot.docChanges) {
        final rawData = docChange.doc.data();

        // Se os dados forem nulos ou estiverem vazios, ignora
        if (rawData == null || rawData.isEmpty) continue;

        final expData = Map<String, dynamic>.from(rawData);
        final String updatedBy = expData[updatedByCol] ?? "";

        // Se o UID não for igual ao updatedByCol, significa que a mudança foi feita por outra pessoa
        if (updatedBy != uid) {
          expData.remove(updatedByCol);

          switch (docChange.type) {
            case DocumentChangeType.added:
            case DocumentChangeType.modified:
              await db.updateData(expTable, expData);
              break;
            case DocumentChangeType.removed:
              await db.removeExperiment(expData[idCol]);
              break;
          }
        }
      }
    });

    _subscriptions.add(experimentsSub);

    // Listener para cada tipo de dado dentro de cada experimento
    projectRef.collection(expTable).get().then((expSnapshot) {
      for (final expDoc in expSnapshot.docs) {
        final expId = expDoc.id;

        final subCalib = projectRef
            .collection(expTable)
            .doc(expId)
            .collection(calibrationDataTable)
            .doc(dataCol)
            .snapshots()
            .listen((calibSnap) async {
              if (calibSnap.exists) {
                final calibData = calibSnap.data()!;
                final String updatedBy = calibData[updatedByCol] ?? "";

                if (updatedBy != uid) {
                  calibData.remove(updatedByCol);
                  await db.updateData(
                    calibrationDataTable,
                    calibData,
                  ); // Atualiza o banco de dados
                }
              }
            });

        final subString = projectRef
            .collection(expTable)
            .doc(expId)
            .collection(stringDataTable)
            .doc(dataCol)
            .snapshots()
            .listen((stringSnap) async {
              if (stringSnap.exists) {
                final stringData = stringSnap.data()!;
                final String updatedBy = stringData[updatedByCol] ?? "";

                if (updatedBy != uid) {
                  stringData.remove(updatedByCol);
                  await db.updateData(
                    stringDataTable,
                    stringData,
                  ); // Atualiza o banco de dados
                }
              }
            });

        final subSensor = projectRef
            .collection(expTable)
            .doc(expId)
            .collection(dataTable)
            .snapshots()
            .listen((sensorSnap) async {
              for (final docChange in sensorSnap.docChanges) {
                final doc = docChange.doc;
                final rawData = doc.data();

                // Verifica se o dado é nulo ou vazio antes de continuar
                if (rawData == null || rawData.isEmpty) continue;
                log(rawData.toString(), name: "log");

                final data = Map<String, dynamic>.from(rawData);
                log(data.toString(), name: "looooooooooooooog");
                final String updatedBy = data[updatedByCol] ?? "";

                if (updatedBy != uid) {
                  data.remove(updatedByCol);
                  switch (docChange.type) {
                    case DocumentChangeType.added:
                    case DocumentChangeType.modified:
                      await db.updateData(dataTable, data);
                      break;
                    case DocumentChangeType.removed:
                      await db.removeData(data[idCol]);
                      break;
                  }
                }
              }
            });

        _subscriptions.addAll([subCalib, subString, subSensor]);
      }
    });
  }

  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
  }
}
