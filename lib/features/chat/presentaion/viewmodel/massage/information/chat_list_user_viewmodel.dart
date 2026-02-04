  import 'dart:async';
  import 'package:flutter_riverpod/flutter_riverpod.dart';
  import '../../../../core/utilties/helpers/message_type_enum.dart';
  import '../../../../core/utilties/massages/message_utils.dart';
  import '../../../../domain/entities/message/message_entity.dart';
  import '../../../../domain/usecase/massage/get_stream_messages_usecase.dart';
  import '../../../state/massage/information/chat_list_user_state.dart';
  import '../../../state/massage/model/local/local_blocked_message.dart';
  import '../../../state/massage/model/notifier/temp_messages_viewmodel.dart';
  import '../../../state/massage/model/temp/temp_massage_entity.dart';
  import '../../../state/massage/model/temp/temp_message_wrapper_entity.dart';

  class ChatListViewModel extends StateNotifier<ChatListState> {
    final GetStreamMessagesUseCase getStreamMessagesUseCase;
    final List<LocalBlockedMessage> Function() getLocalBlocked;
    final List<TempMessage> Function() getTempMessages;
    final String currentUserId;
    final TempMessageNotifier tempMessageNotifier;

    StreamSubscription? _subscription;

    ChatListViewModel({
      required this.getStreamMessagesUseCase,
      required this.getLocalBlocked,

      required this.currentUserId,
      required this.tempMessageNotifier,
      required this.getTempMessages,
    }) : super(ChatListState());

    bool isMyMessage(dynamic message) {
      return MessageUtils.extractSenderId(message) == currentUserId;
    }

    void init(String chatId) {
      state = state.copyWith(isLoading: true);

      _subscription?.cancel();

      _subscription = getStreamMessagesUseCase.execute(chatId).listen(
            (firestoreMessages) {
          final localMessages = getLocalBlocked();
          final tempMessages = getTempMessages();

          final tempActive = tempMessages.where((t) => t.chatId == chatId && !t.isSentToServer)
                  .toList();
          final local = localMessages.where((m) => m.chatId == chatId).toList();

          final tempToDelete = tempActive.where((t) =>
          t.serverMessageId != null &&
              firestoreMessages.any((f) =>
              MessageUtils.extractMessageId(f) == t.serverMessageId));

          for (var t in tempToDelete) {
            tempMessageNotifier.removeTempMessage(t.id);
          }

          final wrappedTemp = tempActive
              .where((t) => !tempToDelete.contains(t))
              .map((t) => TempMessageWrapper.fromTempMessage(
            temp: t,
            senderId: currentUserId,
          ))
              .toList();

          final combined = [
            ...wrappedTemp,
            ...firestoreMessages,
            ...local,
          ];

          combined.sort((a, b) =>
              MessageUtils.extractTime(a).compareTo(MessageUtils.extractTime(b)));

          final media = combined
              .where((m) =>
          MessageUtils.extractType(m) == EnumData.image ||
              MessageUtils.extractType(m) == EnumData.gif ||
              MessageUtils.extractType(m) == EnumData.video)
              .map((m) => MessageUtils.extractText(m))
              .toList();

          state = state.copyWith(
            messages: combined,
            allMedia: media,
            isLoading: false,
          );
        },
        onError: (e) {
          state = state.copyWith(
            error: e.toString(),
            isLoading: false,
          );
        },
      );
    }

    void refresh(String chatId) {
      final localMessages = getLocalBlocked();
      final tempMessages = getTempMessages();

      final firestoreMessages =
      state.messages.whereType<MessageEntity>().toList();

      for (var fireMsg in firestoreMessages) {
        final matchTemp = tempMessages.where((t) =>
        t.serverMessageId == MessageUtils.extractMessageId(fireMsg));

        for (var t in matchTemp) {
          tempMessageNotifier.removeTempMessage(t.id);
        }
      }

      final tempActive = tempMessages
          .where((t) => t.chatId == chatId && !t.isSentToServer)

          .map((t) => TempMessageWrapper.fromTempMessage(
        temp: t,
        senderId: currentUserId,
      ))
          .toList();

      final combined = [
        ...firestoreMessages,
        ...tempActive,
        ...localMessages.where((m) => m.chatId == chatId),
      ];

      combined.sort((a, b) =>
          MessageUtils.extractTime(a).compareTo(MessageUtils.extractTime(b)));

      state = state.copyWith(messages: combined);
    }

    @override
    void dispose() {
      _subscription?.cancel();
      super.dispose();
    }



    List<String> gelMedia({
      required String chatId,
      required List<MessageEntity> firestoreMessages,
      required List<LocalBlockedMessage> localMessages,
      required List<TempMessage> tempMessages,
    }) {
      final remote = firestoreMessages
          .where((m) => MessageUtils.extractChatId(m) == chatId)
          .toList();
      final local = localMessages.where((m) => m.chatId == chatId).toList();
      final tempsWrapped = tempMessages
          .where((t) =>
      t.chatId == chatId && !t.isSentToServer && t.serverMessageId == null)
          .map((t) => TempMessageWrapper.fromTempMessage(
        temp: t,
        senderId: currentUserId,
      ))
          .toList();

      final combined = <dynamic>[...remote, ...local, ...tempsWrapped];

      return combined
          .where((m) =>
      MessageUtils.extractType(m) == EnumData.image ||
          MessageUtils.extractType(m) == EnumData.gif ||
          MessageUtils.extractType(m) == EnumData.video)
          .map((m) => MessageUtils.extractText(m))
          .toList();
    }

    int getMediaIndex( String messageUrl) {
      final media = state.allMedia;
      return media.indexOf(messageUrl);
    }

  }