import 'package:firebase_auth/firebase_auth.dart';
import 'package:pfc_app/features/auth/domain/user_entity.dart';

class UserModel extends UserEntity {
  UserModel(
      {required super.name,
      required super.uid,
      required super.email,
      required super.emailVerified,
      required super.photo});

  factory UserModel.fromFirebase(User user) {
    return UserModel(
        uid: user.uid,
        name: user.displayName,
        email: user.email,
        emailVerified: user.emailVerified,
        photo: user.photoURL);
  }
}
