import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/repositories/auth_user_repository.dart';


class AuthUserRepositoryImpl implements AuthUserRepository {
  final FirebaseAuth auth;

  AuthUserRepositoryImpl(this.auth);

  @override
  String? getCurrentUserId() => auth.currentUser?.uid;

  @override
  String? getCurrentUserPhone() => auth.currentUser?.phoneNumber;

}
