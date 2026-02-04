

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../profile/presentation/provider/block/usecases/is_blocked_privacy_usecase_provider.dart';
import '../../../../../profile/presentation/provider/lock/usecases/provider.dart';
import '../../../../../user/presentation/provider/user_provider.dart';
import '../../../state/contact/archive/archive_chat_contact_state.dart';
import '../../../viewmodel/contact/contact/archive/archive_chat_contact_viewmodel.dart';
import '../usecase/chat_group_contact_usecase_provider.dart';
import '../usecase/chat_user_contact_usecase_provider.dart';

final archiveChatContactViewModelProvider =
StateNotifierProvider<ArchiveChatContactViewModel, ArchiveChatState>((ref) {
  final archiveUseCase = ref.read(archiveChatUseCaseProvider);
  final getArchivedUseCase = ref.read(getArchivedChatsUseCaseProvider);
  final getUnarchivedUseCase = ref.read(getUnarchivedChatsUseCaseProvider);
  final unarchiveChatUseCase=ref.read(unarchiveChatUseCaseProvider);
  final currentUserUid = ref.read(cachedCurrentUserProvider)!.uid;
  final isBlockedUsers=ref.read(isBlockedUsersUseCaseProvider);
  final IsChatLockedUseCase=ref.read(isChatLockedUseCaseProvider);
  final archiveGroup = ref.watch(archiveGroupChatUseCaseProvider);
  final unarchiveGroup = ref.watch(unarchiveGroupChatUseCaseProvider);
  final getArchivedGroups = ref.watch(getArchivedGroupsUseCaseProvider);
  final getUnarchivedGroups = ref.watch(getUnarchivedGroupsUseCaseProvider);
  return ArchiveChatContactViewModel(
    archiveChatUseCase: archiveUseCase,
    getArchivedChatsUseCase: getArchivedUseCase,
    getUnarchivedChatsUseCase: getUnarchivedUseCase, unarchiveChatUseCase:unarchiveChatUseCase,
    currentUserUid: currentUserUid, isBlockedUsersUseCase: isBlockedUsers, isChatLockedUseCase: IsChatLockedUseCase,
    archiveGroupChatUseCase: archiveGroup,
    unarchiveGroupChatUseCase: unarchiveGroup,
    getArchivedGroupsUseCase: getArchivedGroups,
    getUnarchivedGroupsUseCase: getUnarchivedGroups,
  );
});