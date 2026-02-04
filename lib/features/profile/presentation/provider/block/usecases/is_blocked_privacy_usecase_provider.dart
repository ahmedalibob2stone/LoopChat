import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/profile/domain/usecase/blocking/is_blocked_users_usecase.dart';




import '../../../../../auth/presentation/providers/repsoitory/auth_api_reposiory_provider.dart';

import '../repository/provider.dart';

final isBlockedUsersUseCaseProvider = Provider<IsBlockedUsersUseCase>((ref) {
  final repository = ref.watch(blockUserRepositoryProvider);
  final auth = ref.read(authUserRepositoryProvider);

  return IsBlockedUsersUseCase(repository,auth);
});
