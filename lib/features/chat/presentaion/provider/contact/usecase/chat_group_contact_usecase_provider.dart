

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/usecase/contact/group/archive_group_chat_usecase.dart';
import '../../../../domain/usecase/contact/group/delete_group_chat_messages_usecase.dart';
import '../../../../domain/usecase/contact/group/get_archived_groups_usecase.dart';
import '../../../../domain/usecase/contact/group/get_chat_group_usecase.dart';
import '../../../../domain/usecase/contact/group/get_unarchived_groups_usecase.dart';
import '../../../../domain/usecase/contact/group/mark_group_messages_asSeen_usecase.dart';
import '../../../../domain/usecase/contact/group/open_group_chat_usecase.dart';
import '../../../../domain/usecase/contact/group/search_group_usecase.dart';
import '../../../../domain/usecase/contact/group/unarchive_group_chat_usecase.dart';
import '../repository/chat_group_contact_repository_provider.dart';



//GetChatGroupsUseCase

final getChatGroupsUseCaseProvider = Provider<GetChatGroupsUseCase>((ref) {
  final repository = ref.watch(chatGroupContactRepositoryProvider);
  return GetChatGroupsUseCase(repository);
});

//SearchGroupUseCase
final searchGroupUseCaseProvider = Provider<SearchGroupUseCase>((ref) {
  final repository = ref.watch(chatGroupContactRepositoryProvider);
  return SearchGroupUseCase(repository);
});



//OpenGroupChatUseCase

final openGroupChatUseCaseProvider = Provider<OpenGroupChatUseCase>((ref) {
  final repository = ref.watch(chatGroupContactRepositoryProvider);
  return OpenGroupChatUseCase(repository);
});

//GetGroupDataUseCase


//GetGroupDataUseCase

final markGroupMessagesAsSeenUseCaseProvider = Provider<MarkGroupMessagesAsSeenUseCase>((ref) {
  final repository = ref.watch(chatGroupContactRepositoryProvider);
  return MarkGroupMessagesAsSeenUseCase(repository);
});

final archiveGroupChatUseCaseProvider = Provider<ArchiveGroupChatUseCase>((ref) {
  final repo = ref.read(chatGroupContactRepositoryProvider);
  return ArchiveGroupChatUseCase(repo);
});

final unarchiveGroupChatUseCaseProvider = Provider<UnarchiveGroupChatUseCase>((ref) {
  final repo = ref.read(chatGroupContactRepositoryProvider);
  return UnarchiveGroupChatUseCase(repo);
});
final getArchivedGroupsUseCaseProvider = Provider<GetArchivedGroupsUseCase>((ref) {
  final repo = ref.read(chatGroupContactRepositoryProvider);
  return GetArchivedGroupsUseCase(repo);
});
final getUnarchivedGroupsUseCaseProvider = Provider<GetUnarchivedGroupsUseCase>((ref) {
  final repo = ref.read(chatGroupContactRepositoryProvider);
  return GetUnarchivedGroupsUseCase(repo);
});
final deleteGroupChatMessagesUseCaseProvider = Provider<DeleteGroupChatMessagesUseCase>((ref) {
  final repository = ref.read(chatGroupContactRepositoryProvider);
  return DeleteGroupChatMessagesUseCase(repository);
});