import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../user/domain/entities/user_entity.dart';
import '../../../../../user/presentation/provider/usecases/user_usecase_provider.dart';
import '../../../viewmodel/story/seen_users_viewmodel.dart';

final seenUsersViewModelProvider =
StateNotifierProvider<SeenUsersViewModel, AsyncValue<Map<String, UserEntity?>>>(
      (ref) {
    final useCase = ref.read(getUserByIdUseCaseProvider);
    return SeenUsersViewModel(useCase);
  },
);
