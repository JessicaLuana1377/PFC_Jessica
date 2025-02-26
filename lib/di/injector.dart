import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:pfc_app/features/calibration/calibration.dart';
import 'package:pfc_app/features/charts/calibration_cartesian_chart.dart';
import 'package:pfc_app/features/charts/custom_cartesian_chart.dart';
import 'package:pfc_app/features/database/db_manipulator.dart';
import 'package:pfc_app/features/home/presentation/home_viewmodel.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/calibration_view_model.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/reader_hp_view_model.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/reader_view_model.dart';
import 'package:pfc_app/navigation/navigator_service.dart';
import 'package:pfc_app/core/utils/show_pop_up.dart';
import 'package:pfc_app/features/auth/data/repository_impl.dart';
import 'package:pfc_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:uuid/uuid.dart';

final getIt = GetIt.instance;

void setup() {
  getIt.registerFactory<Calibration>(() => Calibration());
  getIt.registerFactory<CustomCartesianChart>(() => CustomCartesianChart());
  getIt.registerFactory<CalibrationCartesianChart>(
    () => CalibrationCartesianChart(getIt()),
  );

  getIt.registerFactory<CalibrationViewModel>(
    () => CalibrationViewModel(getIt(), getIt()),
  );
  getIt.registerFactory<ReaderViewModel>(
    () => ReaderViewModel(getIt(), getIt()),
  );
  getIt.registerFactory<ReaderHPViewModel>(
    () => ReaderHPViewModel(getIt(), getIt()),
  );

  getIt.registerSingleton<DBManipulator>(DBManipulator());
  getIt.registerSingleton<Uuid>(const Uuid());
  getIt.registerSingleton<PopUp>(PopUp());
  getIt.registerSingleton<FirebaseAuth>(FirebaseAuth.instance);
  getIt.registerSingleton<AuthRepositoryImpl>(
    AuthRepositoryImpl(
      getIt(),
      GoogleSignIn(),
      GoogleAuthProvider.credential,
      getIt(),
    ),
  );
  getIt.registerSingleton<NavigatorService>(NavigatorService());
  getIt.registerSingleton<AuthViewModel>(AuthViewModel(getIt(), getIt()));
  getIt.registerSingleton<HomePageViewModel>(
    HomePageViewModel(getIt(), getIt(), getIt(), getIt()),
  );
}
