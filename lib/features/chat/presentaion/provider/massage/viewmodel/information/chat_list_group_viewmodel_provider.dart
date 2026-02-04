import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../../../state/massage/information/chat_list_group_state.dart';
import '../../../../state/massage/model/temp/temp_massage_entity.dart';
import '../../../../viewmodel/massage/information/chat_list_group_viewmodel.dart';
import '../../state/temp/temp_messages_view_model.dart';
import '../../usecase/provider.dart';

final groupChatListViewModelProvider = StateNotifierProvider.family<GroupChatListViewModel,
    GroupChatListState, String>(
      (ref, chatId) {
    final getGroupUseCase = ref.read(getGroupChatStreamUseCaseProvider);
    final currentUser = ref.watch(currentUserStreamProvider).value;
    if (currentUser == null) {
      throw Exception("Current user not available yet");
    }
    final tempMsgNotifier = ref.read(tempMessageProvider.notifier);
    final vm = GroupChatListViewModel(
      getGroupChatStreamUseCase: getGroupUseCase, currentUserId: currentUser.uid,
        tempMessageNotifier: tempMsgNotifier, getTempMessages: () => ref.read(tempMessageProvider),


        );
    ref.listen<List<TempMessage>>(tempMessageProvider, (_, __) {
      vm.refresh(chatId);
    });
    vm.init(chatId);

    return vm;
  },
);
