
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/usecase/contact/user/archive_chat_usecase.dart';
import '../../../../domain/usecase/contact/user/delete_chat_usecase.dart';
import '../../../../domain/usecase/contact/user/get_archived_chats_usecase.dart';
import '../../../../domain/usecase/contact/user/get_chat_contact_usecase.dart';
import '../../../../domain/usecase/contact/user/get_unarchived_chats_use_case.dart';
import '../../../../domain/usecase/contact/user/mark_messages_as_seen_usecase.dart';
import '../../../../domain/usecase/contact/user/search_contact_usecase.dart';
import '../../../../domain/usecase/contact/user/unarchive_chat_usecase.dart';
import '../../massage/data/provider.dart';
import '../repository/chat_user_contact_repository_provider.dart';


final SearchContactUseCaseProvider=Provider<SearchContactUseCase>((ref)
{final repository=ref.watch(chatUserContactRepositoryProvider);
  return SearchContactUseCase(repository: repository);

}
);
final archiveChatUseCaseProvider = Provider<ArchiveChatUseCase>((ref) {
  final repository = ref.watch(chatUserContactRepositoryProvider);
  return ArchiveChatUseCase(repository: repository);
});

final getUnarchivedChatsUseCaseProvider = Provider<GetUnarchivedChatsUseCase>((ref) {
  final repository = ref.watch(chatUserContactRepositoryProvider);
  return GetUnarchivedChatsUseCase(repositiry:repository);
});

final getArchivedChatsUseCaseProvider = Provider<GetArchivedChatsUseCase>((ref) {
  final repository = ref.watch(chatUserContactRepositoryProvider);
  return GetArchivedChatsUseCase(repository: repository);
});

final unarchiveChatUseCaseProvider = Provider<UnarchiveChatUseCase>((ref) {
  final repository = ref.watch(chatUserContactRepositoryProvider);
  return UnarchiveChatUseCase(repository: repository);
});

final deleteChatUseCaseProvider = Provider<DeleteChatUseCase>((ref) {
  final repository = ref.watch(chatUserContactRepositoryProvider);
  return DeleteChatUseCase(repository);
});
final getChatContactUsecaseProvider = Provider<GetChatContactsUseCase>((ref) {
  final repository = ref.read(chatUserContactRepositoryProvider);
  return GetChatContactsUseCase( repository: repository);
});
//MarkMessagesAsSeenUseCase
final markMessagesAsSeenUseCaseProvider = Provider<MarkMessagesAsSeenUseCase>((ref) {
  final repo = ref.watch(chatUserContactRepositoryProvider);
     return MarkMessagesAsSeenUseCase(repo);
});
