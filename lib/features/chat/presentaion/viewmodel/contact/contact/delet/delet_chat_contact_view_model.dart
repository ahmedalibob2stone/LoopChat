import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../domain/entities/selected_chat.dart';
import '../../../../../domain/usecase/contact/group/delete_group_chat_messages_usecase.dart';
import '../../../../../domain/usecase/contact/user/delete_chat_usecase.dart';
import '../../../../state/contact/delet/delet_chat_contact_state.dart';


class DeleteChatContactViewModel extends StateNotifier<DeleteChatContactState> {
  final DeleteChatUseCase deleteChatUseCase;
  final DeleteGroupChatMessagesUseCase deleteGroupChatUseCase;

  DeleteChatContactViewModel({
    required this.deleteChatUseCase,
    required this.deleteGroupChatUseCase,
  }) : super(DeleteChatContactState());

  Future<void> deleteSelectedChats() async {
    if (state.selectedChats.isEmpty) return;

    state = state.copyWith(isLoading: true, isSuccess: false, errorMessage: null);

    try {
      final futures = state.selectedChats.map((chat){
        if (chat.isGroup) {
          return deleteGroupChatUseCase.execute(groupId: chat.id);
        } else {
          return deleteChatUseCase(receiverId:chat.id);
        }
      }).toList();
      await Future.wait(futures);
      state = state.copyWith(isLoading: false, isSuccess: true);

    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isSuccess: false,
        errorMessage:'failed delet chat',
          selectedChats: {}
      );
    }
  }
  void toggleSelection(SelectedChat chat) {
    final newSet = {...state.selectedChats};
    if (newSet.contains(chat)) newSet.remove(chat);
    else newSet.add(chat);
    state = state.copyWith(selectedChats: newSet);
  }

  void clearSelection() => state = state.copyWith(selectedChats: {});
}
