import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../domain/usecase/contact/group/mark_group_messages_asSeen_usecase.dart';
import '../../../../../domain/usecase/contact/group/open_group_chat_usecase.dart';
import '../../../../../domain/usecase/contact/user/mark_messages_as_seen_usecase.dart';
import '../../../../state/contact/mark massages/mark_massages_state.dart';
class MarkMassagesViewmodel extends StateNotifier<MarkMassagesState> {

  final OpenGroupChatUseCase openGroupChatUseCase;
  final MarkGroupMessagesAsSeenUseCase markGroupMessagesAsSeenUseCase;

  final String currentUserUid;
  final MarkMessagesAsSeenUseCase  markMessagesAsSeenUseCase;


  MarkMassagesViewmodel({

    required this.openGroupChatUseCase,
    required this.markGroupMessagesAsSeenUseCase,

    required this.currentUserUid,
 required this.markMessagesAsSeenUseCase,
  }) : super(MarkMassagesState());


  Future<void> markGroupMessagesAsSeen({
    required String groupId,
  }) async {
    state = state.copyWith(isMarkingAsSeen: true, markSeenError: null);
    try {
      await markGroupMessagesAsSeenUseCase.execute(groupId: groupId, uid: currentUserUid);
      await openGroupChatUseCase.execute(groupId);

    } catch (e) {
      state = state.copyWith(markSeenError: e.toString());
    } finally {
      state = state.copyWith(isMarkingAsSeen: false);
    }
  }
  Future<void> markChatUserMessagesAsSeen({
    required String receiverId,
  }) async {
    state = state.copyWith(isLoading: true,isMarkingAsSeen: true, markSeenError: null);
    try {
      await markMessagesAsSeenUseCase.execute(receiverId);
    } catch (e) {
      state = state.copyWith(isLoading:false,isMarkingAsSeen:false,markSeenError: e.toString());
    } finally {
      state = state.copyWith(isMarkingAsSeen: false);
    }
  }


}
