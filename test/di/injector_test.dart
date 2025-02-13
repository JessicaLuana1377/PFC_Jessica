import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:pfc_app/navigation/navigator_service.dart';
import 'package:pfc_app/core/utils/show_pop_up.dart';
import 'package:pfc_app/features/auth/data/repository_impl.dart';
import 'package:pfc_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';

import 'injector_test.mocks.dart';

@GenerateMocks([
  PopUp,
  FirebaseAuth,
  AuthRepositoryImpl,
  NavigatorService,
  AuthViewModel,
  UserCredential,
  User,
  GoogleSignIn,
  GoogleSignInAccount,
  GoogleSignInAuthentication,
])
final getIt = GetIt.instance;

void main() {}

void setupMock() {
  getIt.registerSingleton<GoogleSignInAccount>(MockGoogleSignInAccount());
  getIt.registerSingleton<GoogleSignInAuthentication>(
      MockGoogleSignInAuthentication());
  getIt.registerSingleton<GoogleSignIn>(MockGoogleSignIn());
  getIt.registerSingleton<PopUp>(MockPopUp());
  getIt.registerSingleton<FirebaseAuth>(MockFirebaseAuth());
  getIt.registerSingleton<AuthRepositoryImpl>(MockAuthRepositoryImpl());
  getIt.registerSingleton<NavigatorService>(MockNavigatorService());
  getIt.registerSingleton<AuthViewModel>(MockAuthViewModel());
}
