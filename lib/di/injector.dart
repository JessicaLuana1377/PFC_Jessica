import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:pfc_app/features/home/presentation/home_viewmodel.dart';
import 'package:pfc_app/navigation/navigator_service.dart';
import 'package:pfc_app/core/utils/show_pop_up.dart';
import 'package:pfc_app/features/auth/data/repository_impl.dart';
import 'package:pfc_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:uuid/uuid.dart';

final getIt = GetIt.instance;

void setup() {
  getIt.registerSingleton<Uuid>(const Uuid());
  getIt.registerSingleton<PopUp>(PopUp());
  getIt.registerSingleton<FirebaseAuth>(FirebaseAuth.instance);
  getIt.registerSingleton<AuthRepositoryImpl>(AuthRepositoryImpl(
      getIt(), GoogleSignIn(), GoogleAuthProvider.credential, getIt()));
  getIt.registerSingleton<NavigatorService>(NavigatorService());
  getIt.registerSingleton<AuthViewModel>(AuthViewModel(getIt(), getIt()));
  getIt.registerSingleton<HomePageViewModel>(
      HomePageViewModel(getIt(), getIt()));
}
