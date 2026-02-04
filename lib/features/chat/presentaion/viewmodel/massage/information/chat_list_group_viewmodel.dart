import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../group/domain/entities/group_entity.dart';
import '../../../../core/utilties/helpers/message_type_enum.dart';
import '../../../../core/utilties/massages/message_utils.dart';
import '../../../../domain/entities/message/message_entity.dart';
import '../../../../domain/usecase/massage/get_group_chat_stream_usecase.dart';
import '../../../state/massage/information/chat_list_group_state.dart';
import '../../../state/massage/model/notifier/temp_messages_viewmodel.dart';
import '../../../state/massage/model/temp/temp_massage_entity.dart';
import '../../../state/massage/model/temp/temp_message_wrapper_entity.dart';

class GroupChatListViewModel extends StateNotifier<GroupChatListState> {
  final GetGroupChatStreamUseCase getGroupChatStreamUseCase;
  final String currentUserId;
  StreamSubscription? _subscription;
  final List<TempMessage> Function() getTempMessages;
  final TempMessageNotifier tempMessageNotifier;

  GroupChatListViewModel({
    required this.getGroupChatStreamUseCase,
    required this.currentUserId,
    required this.tempMessageNotifier,
    required this.getTempMessages,
  }) : super(GroupChatListState());


  void init(String groupId) {
    state = state.copyWith(isLoading: true);

    _subscription?.cancel();

    _subscription = getGroupChatStreamUseCase.execute(groupId).listen(
          (firestoreMessages) {
            final tempMessages = getTempMessages();

            final tempActive = tempMessages.where((t) => t.chatId == groupId && !t.isSentToServer)
                .toList();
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
            final sorted = [...firestoreMessages,...wrappedTemp];
        sorted.sort((a, b) => MessageUtils.extractTime(a).compareTo(MessageUtils.extractTime(b)));

        state = state.copyWith(
          messages: sorted,
          isLoading: false,
        );
      },
      onError: (e) {
        state = state.copyWith(error: e.toString(), isLoading: false);
      },
    );
  }

  void refresh(String groupId) {
    final tempMessages = getTempMessages();
    final firestoreMessages = state.messages.whereType<MessageEntity>().toList();
    for (var fireMsg in firestoreMessages) {
      final matchTemp = tempMessages.where((t) =>
      t.serverMessageId == MessageUtils.extractMessageId(fireMsg));

      for (var t in matchTemp) {
        tempMessageNotifier.removeTempMessage(t.id);
      }
    }

    final tempActive = tempMessages
        .where((t) => t.chatId == groupId && !t.isSentToServer)

        .map((t) => TempMessageWrapper.fromTempMessage(
      temp: t,
      senderId: currentUserId,
    ))
        .toList();
    final combined = [
      ...firestoreMessages,
      ...tempActive,
    ];

    combined.sort((a, b) => MessageUtils.extractTime(a).compareTo(MessageUtils.extractTime(b)));
       state = state.copyWith(messages: combined);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> markMessagesAsSeen(String chatId) async {
    try {
      state = state.copyWith(isLoading: true);
      await Future.delayed(const Duration(milliseconds: 100));
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  List<String> getAllMedia({
    required String groupId,
    required List<GroupEntity> firestoreMessages,

  }) {
    final remote = firestoreMessages.where((m) => MessageUtils.extractChatId(m) == groupId).toList();

    final combined = <dynamic>[...remote];
    return combined
        .where((m) =>
    MessageUtils.extractType(m) == EnumData.image ||
        MessageUtils.extractType(m) == EnumData.gif ||
        MessageUtils.extractType(m) == EnumData.video)
        .map((m) => MessageUtils.extractText(m))
        .toList();
  }
}

