import '../massage replay/massage_replay.dart';



class ChatInputState {
  final bool isProcessing;
  final bool isRecording;
  final bool isShowEmoji;
  final bool isShowSendMessage;
  final String? error;
  final MessageReply? reply;
  final String? blockMassage;
  const ChatInputState({
    this.isProcessing = false,
    this.isRecording = false,
    this.isShowEmoji = false,
    this.isShowSendMessage = false,
    this.error,
    this.reply,
    this.blockMassage,
  });

  ChatInputState copyWith({
    bool? isProcessing,
    bool? isRecording,
    bool? isShowEmoji,
    bool? isShowSendMessage,
    String? error,
    MessageReply? reply,
    String? blockMassage,

  }) {
    return ChatInputState(
      isProcessing: isProcessing ?? this.isProcessing,
      isRecording: isRecording ?? this.isRecording,
      isShowEmoji: isShowEmoji ?? this.isShowEmoji,
      isShowSendMessage: isShowSendMessage ?? this.isShowSendMessage,
      error: error,
      reply: reply ?? this.reply,
      blockMassage: blockMassage ?? this.blockMassage,

    );
  }
}
