

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../auth/presentation/providers/repsoitory/auth_api_reposiory_provider.dart';
import '../../../../../user/presentation/provider/repository/repository_provider.dart';
import '../../../../domain/usecase/blocking/is_blocked_me_user_usecase.dart';
import '../repository/provider.dart';

final isBlockedMeUsersUseCaseProvider = Provider<IsBlockedMeUsersUseCase>((ref) {
  final repository = ref.watch(blockUserRepositoryProvider);
  final auth = ref.read(authUserRepositoryProvider);

  return IsBlockedMeUsersUseCase(repository,auth);
});
