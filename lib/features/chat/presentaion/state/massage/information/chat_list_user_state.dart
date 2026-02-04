import '../../../../domain/entities/message/message_entity.dart';
import '../model/massage ui/massage_ui_model.dart';
import '../model/massage ui/replay_massage_ui.dart';

class ChatListState {
  final List<BaseMessage> messages;
  final bool isLoading;
  final bool isDeleting;
  final String? error;
  final List<String> allMedia;
  final List<MessageUIModel> messagesUi;
  final List<MessageUI> messagesU;

  ChatListState({
    this.messages = const [],
    this.isLoading = false,
    this.isDeleting = false,
    this.error,
    this.allMedia = const [],
    this.messagesUi = const [],
    this.messagesU = const [],

  });

  ChatListState copyWith({
    List<BaseMessage>? messages,
    bool? isLoading,
    bool? isDeleting,
    String? error,
    List<String>? allMedia,
    List<MessageUIModel>? messagesUi,
    List<MessageUI>? messagesU,


  }) {
    return ChatListState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isDeleting: isDeleting ?? this.isDeleting,
      error: error,
      allMedia: allMedia ?? this.allMedia,
      messagesUi: messagesUi ?? this.messagesUi,
      messagesU: messagesU ?? this.messagesU,

    );
  }
}
