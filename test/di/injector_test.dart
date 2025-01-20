import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/annotations.dart';
import 'package:pfc_app/Navigation/navigator_service.dart';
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
])
final getIt = GetIt.instance;
void main() {}

void setupMock() {
  getIt.registerSingleton<PopUp>(MockPopUp());
  getIt.registerSingleton<FirebaseAuth>(MockFirebaseAuth());
  getIt.registerSingleton<AuthRepositoryImpl>(MockAuthRepositoryImpl());
  getIt.registerSingleton<NavigatorService>(MockNavigatorService());
  getIt.registerSingleton<AuthViewModel>(MockAuthViewModel());
}
