import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utilties/massages/message_utils.dart';
import '../../../../domain/usecase/massage/delete_message_usecase.dart';
import '../../../state/massage/dalet_massages_state.dart';
class DeleteMassagesViewModel  extends StateNotifier<DaletMassagesState> {
  final DeleteMessageUseCase deleteMessageUseCase;
  DeleteMassagesViewModel({
    required this.deleteMessageUseCase,
  }) : super(const DaletMassagesState());
  Future<void> deleteMessage({
    required dynamic message, required bool isGroupChat
  }) async {
    state = state.copyWith(error:null,isDeleting: true);

    if(isGroupChat) return;
    try {
      final chatId = MessageUtils.extractChatId(message);
      final messageId = MessageUtils.extractMessageId(message);
      await deleteMessageUseCase.execute(
        chatId: chatId,
        messageId: messageId,
      );
      state = state.copyWith(error:'error in deleting massage',isDeleting: false);

    } catch (e) {
      state = state.copyWith(error:'error in deleting massage');

    }
  }
}

