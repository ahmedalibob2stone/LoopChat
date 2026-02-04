

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/chat/presentaion/provider/massage/usecase/provider.dart';
import '../../../../../../user/presentation/provider/stream_provider/stream_providers.dart';

import '../../../../../../profile/presentation/provider/block/usecases/is_blocked_privacy_usecase_provider.dart';
import '../../../../state/massage/sending/chat_input_state.dart';
import '../../../../viewmodel/massage/sending/text_link_message_viewmodel.dart';
import '../../scroll/scrool_to_bottom_provider.dart';
import '../../state/local block/local_blocked_messages_view_model_provider.dart';
import '../../state/temp/temp_messages_view_model.dart';
import '../../stream/massage_replay_provider.dart';



final textLinkMessageViewModelProvider =
StateNotifierProvider.autoDispose<TextLinkMessageViewModel, ChatInputState>((ref) {
  final tempMsgNotifier = ref.read(tempMessageProvider.notifier);
  final localBlocked = ref.read(localBlockedMessagesProvider.notifier);
  final sendTextUseCase = ref.read(sendTextMessageUseCaseProvider);
  final currentUser = ref.watch(currentUserStreamProvider).value;
  final currentUserId = currentUser?.uid ?? '';
  final sendLinkUseCase = ref.read(sendLinkMessageUseCaseProvider);
  final isBlockedUseCase = ref.read(isBlockedUsersUseCaseProvider);
  //final currentUser = ref.read(cachedCurrentUserProvider);
  return TextLinkMessageViewModel(
    tempMessageNotifier: tempMsgNotifier,
    localBlockedNotifier: localBlocked,
    sendTextMessageUseCase: sendTextUseCase,

    sendLinkMessageUseCase: sendLinkUseCase,
    isBlockedUsersUseCase: isBlockedUseCase,
    scrollToBottomController: ref.read(scrollToBottomProvider.notifier),
    messageReplyController: ref.read(messageReplyProvider.notifier),
    currentUser: currentUser,
    currentUserUid:currentUserId,
  );
});
