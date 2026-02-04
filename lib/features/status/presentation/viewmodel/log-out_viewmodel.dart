import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../user/presentation/provider/user_provider.dart';
import '../../domain/usecases/log_out_usecase.dart';

final logoutViewModelProvider = Provider<LogoutViewModel>((ref) {
  final usecase = LogoutUseCase(FirebaseAuth.instance);
  return LogoutViewModel(ref, usecase);
});

class LogoutViewModel {
  final Ref ref;
  final LogoutUseCase logoutUseCase;

  LogoutViewModel(this.ref, this.logoutUseCase);

  Future<void> signOut() async {
    await logoutUseCase();
    ref.read(cachedCurrentUserProvider.notifier).state = null;
  }
}