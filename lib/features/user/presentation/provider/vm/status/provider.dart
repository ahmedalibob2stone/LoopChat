

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../profile/presentation/provider/block/usecases/is_blocked_privacy_usecase_provider.dart';
import '../../../state/status/user_status_state.dart';
import '../../../viewmodel/status/user_status_viewmodel.dart';
import '../../user_provider.dart';
import '../../usecases/status/provider.dart';
final userStatusViewModelProvider = StateNotifierProvider<UserStatusViewModel, UserStatusState>(
        (ref) {
        final currentUserUid = ref.read(cachedCurrentUserProvider)!.uid;

        return UserStatusViewModel(
            updateStatusUseCase: ref.read(updateUserUseCaseProvider),
            getLastSeenUseCase: ref.read(getUserLastSeenUseCaseProvider),
            getOnlineStatusUseCase: ref.read(getUserOnlineStatusUseCaseProvider), currentUserId: currentUserUid,
          isBlockedUsersUseCase: ref.read(isBlockedUsersUseCaseProvider)
        );
    },
);
