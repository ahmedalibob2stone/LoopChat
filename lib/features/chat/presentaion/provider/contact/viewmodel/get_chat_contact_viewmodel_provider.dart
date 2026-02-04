

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../profile/presentation/provider/block/usecases/is_blocked_privacy_usecase_provider.dart';
import '../../../../../profile/presentation/provider/lock/usecases/provider.dart';
import '../../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../../../../user/presentation/provider/user_provider.dart';
import '../../../state/contact/information/get_chat_contact_state.dart';
import '../../../viewmodel/contact/contact/information/get_chat_contact_viewmodel.dart';
import '../usecase/chat_group_contact_usecase_provider.dart';
import '../usecase/chat_user_contact_usecase_provider.dart';

final getChatContactViewModelProvider =
StateNotifierProvider<GetChatContactViewModel, GetChatUserContacState>((ref) {
  final currentUserUid = ref.read(currentUserStreamProvider).value!.uid;
  final isBlockedUsers=ref.read(isBlockedUsersUseCaseProvider);
  final getChatGroupsUseCase = ref.watch(getChatGroupsUseCaseProvider);
  final IsChatLockedUseCase=ref.read(isChatLockedUseCaseProvider);

  final getChatContactUsecase = ref.read(getChatContactUsecaseProvider);
  return GetChatContactViewModel(getChatContactsUseCase: getChatContactUsecase,
      currentUserUid:currentUserUid, isBlockedUsersUseCase: isBlockedUsers, getChatGroupsUseCase: getChatGroupsUseCase,
      isChatLockedUseCase:IsChatLockedUseCase );
});
