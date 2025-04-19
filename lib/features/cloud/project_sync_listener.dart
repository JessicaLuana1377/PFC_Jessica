import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pfc_app/core/settings/constants/sql_constants.dart';
import 'package:pfc_app/features/database/db_manipulator.dart';

class ProjectSyncListener {
  final DBManipulator db;
  final String projectId;
  final FirebaseFirestore firestore;

  late final List<StreamSubscription> _subscriptions;

  ProjectSyncListener({
    required this.db,
    required this.projectId,
    required this.firestore,
  }) {
    _subscriptions = [];

    _startListening();
  }

  void _startListening() {
    final projectRef = firestore.collection(projectsTable).doc(projectId);

    // Listener do projeto
    final projectSub = projectRef.snapshots().listen((snapshot) async {
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.data()!);
        data.remove('userCount'); // ✅ Remove o userCount
        data[inCLoudCol] = true; // ✅ Marca como vindo da nuvem
        data[idCol] = projectId; // ✅ Inclui o ID do projeto

        await db.updateData(projectsTable, data);
      }
    });

    _subscriptions.add(projectSub);

    // Listener para os experimentos
    final experimentsSub = projectRef.collection(expTable).snapshots().listen((
      querySnapshot,
    ) {
      for (final docChange in querySnapshot.docChanges) {
        final rawData = docChange.doc.data();

        // Se os dados forem nulos ou estiverem vazios, ignora
        if (rawData == null || rawData.isEmpty) continue;

        final expData = Map<String, dynamic>.from(rawData);
        expData[idCol] = docChange.doc.id;

        db.updateData(expTable, expData);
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
            .doc('data')
            .snapshots()
            .listen((calibSnap) {
              if (calibSnap.exists) {
                db.updateData(
                  calibrationDataTable,
                  calibSnap.data()!..['id'] = expId,
                );
              }
            });

        final subString = projectRef
            .collection(expTable)
            .doc(expId)
            .collection(stringDataTable)
            .doc('data')
            .snapshots()
            .listen((stringSnap) {
              if (stringSnap.exists) {
                db.updateData(
                  stringDataTable,
                  stringSnap.data()!..['id'] = expId,
                );
              }
            });

        final subSensor = projectRef
            .collection(expTable)
            .doc(expId)
            .collection(dataTable)
            .snapshots()
            .listen((sensorSnap) {
              for (final doc in sensorSnap.docChanges) {
                final rawData = doc.doc.data();

                // Verifica se o dado é nulo ou vazio antes de continuar
                if (rawData == null || rawData.isEmpty) continue;

                final data = Map<String, dynamic>.from(rawData);
                data[expId] = expId; // Ajuda a associar o dado ao experimento

                db.updateData(dataTable, data);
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
