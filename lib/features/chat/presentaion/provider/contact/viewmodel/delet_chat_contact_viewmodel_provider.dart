import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../state/contact/delet/delet_chat_contact_state.dart';
import '../../../viewmodel/contact/contact/delet/delet_chat_contact_view_model.dart';
import '../usecase/chat_group_contact_usecase_provider.dart';
import '../usecase/chat_user_contact_usecase_provider.dart';

final deleteChatContactViewModelProvider = StateNotifierProvider<DeleteChatContactViewModel,
    DeleteChatContactState>((ref) {
  final deleteChatUseCase = ref.read(deleteChatUseCaseProvider);
  final useCase = ref.read(deleteGroupChatMessagesUseCaseProvider);

  return DeleteChatContactViewModel(
  deleteChatUseCase: deleteChatUseCase, deleteGroupChatUseCase: useCase);
});
