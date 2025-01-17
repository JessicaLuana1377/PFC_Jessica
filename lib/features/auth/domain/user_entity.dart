abstract class UserEntity {
  final String? name;
  final String uid;
  final String? email;
  final bool emailVerified;
  final String? photo;

  UserEntity(
      {required this.name,
      required this.uid,
      required this.email,
      required this.emailVerified,
      required this.photo});
}
