import '../../../../domain/entities/selected_chat.dart';

class DeleteChatContactState {
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;
  final Set<SelectedChat> selectedChats;

  DeleteChatContactState({
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
  this.selectedChats = const {},

});

  DeleteChatContactState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? errorMessage,
    Set<SelectedChat>? selectedChats,

  }) {
    return DeleteChatContactState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage,
      selectedChats: selectedChats ?? this.selectedChats,

    );
  }

  factory DeleteChatContactState.initial() => DeleteChatContactState();
}
