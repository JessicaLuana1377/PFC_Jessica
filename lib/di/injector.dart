import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart' as ble;
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:pfc_app/features/ble/data/ble_handler.dart';
import 'package:pfc_app/features/ble/presentation/viewmodel/scan_page_model_view.dart';
import 'package:pfc_app/features/calibration/calibration.dart';
import 'package:pfc_app/features/charts/calibration_cartesian_chart.dart';
import 'package:pfc_app/features/cloud/data_sync_service.dart';
import 'package:pfc_app/features/cloud/project_sync_service.dart';
import 'package:pfc_app/features/database/db_manipulator.dart';
import 'package:pfc_app/features/home/data/reader_model.dart';
import 'package:pfc_app/features/home/domain/projects_entity.dart';
import 'package:pfc_app/features/home/presentation/home_viewmodel.dart';
import 'package:pfc_app/features/reader/data/exp_model.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/buffer_view_model.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/calibration_view_model.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/reader_hp_view_model.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/reader_view_model.dart';
import 'package:pfc_app/features/share/share.dart';
import 'package:pfc_app/navigation/navigator_service.dart';
import 'package:pfc_app/core/utils/show_pop_up.dart';
import 'package:pfc_app/features/auth/data/repository_impl.dart';
import 'package:pfc_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:uuid/uuid.dart';

final getIt = GetIt.instance;

void setup() {
  getIt.registerSingleton<ShareService>(ShareService());

  getIt.registerSingleton<PopUp>(PopUp());
  getIt.registerSingleton<NavigatorService>(NavigatorService());

  getIt.registerSingleton<ble.FlutterReactiveBle>(ble.FlutterReactiveBle());
  getIt.registerSingleton<BleHandler>(BleHandler(getIt()));
  getIt.registerSingleton<ScanPageModelView>(
    ScanPageModelView(getIt(), getIt()),
  );

  getIt.registerFactory<Calibration>(() => Calibration());
  getIt.registerFactory<CalibrationCartesianChart>(
    () => CalibrationCartesianChart(getIt()),
  );

  getIt.registerCachedFactoryParam<BufferViewModel, ExpModel, DataSyncService>(
    (ExpModel exp, DataSyncService sync) => BufferViewModel(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      me: exp,
      dataSyncService: sync,
    ),
  );
  getIt.registerFactoryParam<CalibrationViewModel, ExpModel, DataSyncService>(
    (ExpModel exp, DataSyncService sync) => CalibrationViewModel(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      me: exp,
      dataSyncService: sync,
    ),
  );
  getIt.registerFactoryParam<ReaderViewModel, ExpModel, DataSyncService>(
    (ExpModel exp, DataSyncService sync) => ReaderViewModel(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      me: exp,
      dataSyncService: sync,
    ),
  );
  getIt.registerFactoryParam<ReaderHPViewModel, ReaderModel, DataSyncService>(
    (ReaderModel exp, DataSyncService sync) => ReaderHPViewModel(
      getIt(),
      me: exp,
      dataSyncService: sync,
      navigator: getIt(),
    ),
  );

  getIt.registerSingleton<FirebaseFirestore>(FirebaseFirestore.instance);
  getIt.registerSingleton<DBManipulator>(DBManipulator());
  getIt.registerSingleton<Uuid>(const Uuid());
  getIt.registerSingleton<FirebaseAuth>(FirebaseAuth.instance);
  getIt.registerSingleton<AuthRepositoryImpl>(
    AuthRepositoryImpl(
      getIt(),
      GoogleSignIn(),
      GoogleAuthProvider.credential,
      getIt(),
    ),
  );
  getIt.registerFactoryParam<ProjectSyncService, String, void>(
    (String uid, _) =>
        ProjectSyncService(db: getIt(), firestore: getIt(), uid: uid),
  );
  getIt.registerSingleton<AuthViewModel>(AuthViewModel(getIt(), getIt()));
  getIt.registerCachedFactoryParam<HomePageViewModel, ProjectSyncService, void>(
    (ProjectSyncService cloud, _) => HomePageViewModel(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      cloud: cloud,
    ),
  );
}
