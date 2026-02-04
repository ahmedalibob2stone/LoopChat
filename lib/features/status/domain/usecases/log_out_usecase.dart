import 'package:firebase_auth/firebase_auth.dart';

class LogoutUseCase {
  final FirebaseAuth _firebaseAuth;

  LogoutUseCase(this._firebaseAuth);

  Future<void> call() async {
    await _firebaseAuth.signOut();
  }
}