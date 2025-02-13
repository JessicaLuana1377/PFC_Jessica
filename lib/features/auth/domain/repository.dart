import 'package:pfc_app/features/auth/domain/user_entity.dart';
import 'package:pfc_app/features/auth/domain/auth_status.dart';

import '../../../core/utils/result.dart';

abstract class AuthRepository {
  UserEntity? get user;
  Stream<AuthStatus> get authStatusStream;
  void refreshAuthStatus(UserEntity? data);

  Future<Result<UserEntity, String>> createUserWithEmailAndPassword(
      String name, String email, String password);
  Future<Result<void, String>> deleteCurrentUserAccount();
  Future<Result<UserEntity, String>> logInWithEmailAndPassword(
      String email, String password);
  Future<Result<UserEntity, String>> logInWithGoogle();
  Future<Result<void, String>> logOut();
  Future<Result<void, String>> sendEmailVerificationLink();
  Future<Result<void, String>> sendPasswordResetLink(String email);
}
