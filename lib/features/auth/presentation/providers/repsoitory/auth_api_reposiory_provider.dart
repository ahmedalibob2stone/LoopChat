import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/ repositories/auth_repository_impl.dart';
import '../../../domain/repositories/auth_user_repository.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});
final authUserRepositoryProvider = Provider<AuthUserRepository>((ref) {
  final auth = ref.read(firebaseAuthProvider);
  return AuthUserRepositoryImpl(auth);
});
