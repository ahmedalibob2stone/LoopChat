

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../../../state/massage/information/chat_list_user_state.dart';
import '../../../../state/massage/model/local/local_blocked_message.dart';
import '../../../../state/massage/model/temp/temp_massage_entity.dart';
import '../../../../viewmodel/massage/information/chat_list_user_viewmodel.dart';
import '../../state/local block/local_blocked_messages_view_model_provider.dart';
import '../../state/temp/temp_messages_view_model.dart';
import '../../usecase/provider.dart';


final chatListViewModelProvider =
StateNotifierProvider.family<ChatListViewModel, ChatListState, String>(
      (ref, chatId) {
    final getStreamUseCase = ref.read(getStreamMessagesUseCaseProvider);
    final currentUser = ref.watch(currentUserStreamProvider).value;
    if (currentUser == null) {
      throw Exception("Current user not available yet");
    }


    final tempMsgNotifier = ref.read(tempMessageProvider.notifier);

    final vm = ChatListViewModel(
      getStreamMessagesUseCase: getStreamUseCase,
      getLocalBlocked: () => ref.read(localBlockedMessagesProvider),
      getTempMessages: () => ref.read(tempMessageProvider),
      tempMessageNotifier: tempMsgNotifier,
      currentUserId: currentUser.uid,

    );

    ref.listen<List<TempMessage>>(tempMessageProvider, (_, __) {
      vm.refresh(chatId);
    });

    ref.listen<List<LocalBlockedMessage>>(localBlockedMessagesProvider, (_, __) {
      vm.refresh(chatId);
    });

    vm.init(chatId);
    return vm;
  },
);

