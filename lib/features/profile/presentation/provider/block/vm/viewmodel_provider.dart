import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../../state/block/block_user_state.dart';
import '../../../viewmodel/blocking/block_user_viewmodel.dart';
import '../usecases/block_blocked_privacy_usecase_provider.dart';
import '../usecases/clear_massage_usecase_provider.dart';
import '../usecases/get_blocked_users_usecase_provider.dart';
import '../usecases/is_blocked_me_user_usecase_provider.dart';
import '../usecases/is_blocked_privacy_usecase_provider.dart';
import '../usecases/unblock_blocked_privacy_usecase_provider.dart';


final blockUserViewModelProvider = StateNotifierProvider<BlockUserViewModel, BlockUserState>((ref) {
  final blockUserUseCase = ref.watch(blockUseUseCaseProvider);
  final unblockUserUseCase = ref.watch(unblockUserUseCaseProvider);
  final isblockUserUseCase = ref.watch(isBlockedUsersUseCaseProvider);
  final clearMessagesUseCase = ref.watch(clearMassageUseCaseProvider);
  final isblockMeUserUseCase = ref.watch(isBlockedMeUsersUseCaseProvider);

  final getBlockedUsersUseCase = ref.watch(getBlockedUsersUseCaseProvider );
  final currentUser = ref.watch(currentUserStreamProvider).value;
  final currentUserId = currentUser?.uid ?? '';
  return BlockUserViewModel(
    blockUserUseCase: blockUserUseCase,
    unblockUserUseCase: unblockUserUseCase,
    isblockUserUseCase:isblockUserUseCase,
    clearMessagesUseCase: clearMessagesUseCase, getBlockedUsersUseCase:getBlockedUsersUseCase,
    isblockMeUserUseCase:isblockMeUserUseCase, currentUserUid:currentUserId ,
  );
});

