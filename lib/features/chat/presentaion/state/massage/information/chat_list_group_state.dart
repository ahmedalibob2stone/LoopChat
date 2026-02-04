import '../../../../domain/entities/message/message_entity.dart';
import '../model/massage ui/replay_massage_ui.dart';

class GroupChatListState {
  final List<BaseMessage> messages;
  final bool isLoading;
  final String? error;
  final List<String> allMedia;
  final List<MessageUI> messagesU;
  final bool isMe;
  GroupChatListState({this.messages = const [], this.isLoading = false, this.error,this.allMedia =
  const [],
    this.messagesU = const [],
    this.isMe=false,
  });

  GroupChatListState copyWith({
    List<BaseMessage>? messages,
    bool? isLoading,
    String? error,
     List<String>? allMedia,
    List<MessageUI>? messagesU,
     bool? isMe,


  }) {
    return GroupChatListState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      allMedia: allMedia ?? this.allMedia,
      messagesU: messagesU ?? this.messagesU,
      isMe: isMe ?? this.isMe,

    );
  }
}
