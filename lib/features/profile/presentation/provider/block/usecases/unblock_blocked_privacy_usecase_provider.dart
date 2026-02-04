import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../../../../../auth/presentation/providers/repsoitory/auth_api_reposiory_provider.dart';

import '../../../../domain/usecase/blocking/unblock_user_usecase.dart';
import '../repository/provider.dart';

final unblockUserUseCaseProvider = Provider<UnblockUserUseCase>((ref) {
  final repository = ref.watch(blockUserRepositoryProvider);
  final auth = ref.read(authUserRepositoryProvider);

  return UnblockUserUseCase(repository,auth);
});

