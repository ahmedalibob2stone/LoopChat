import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../user/presentation/provider/user_provider.dart';
import '../../../state/contact/mark massages/mark_massages_state.dart';
import '../../../viewmodel/contact/contact/mark massages/mark_massages_chat_contact_viewmodel.dart';
import '../usecase/chat_group_contact_usecase_provider.dart';
import '../usecase/chat_user_contact_usecase_provider.dart';



final markMassageAsAssenViewModelProvider =
StateNotifierProvider<MarkMassagesViewmodel, MarkMassagesState>((ref){
  final currentUserUid = ref.read(cachedCurrentUserProvider)!.uid;

  final markMessagesAsSeen=ref.read(markMessagesAsSeenUseCaseProvider);

  return MarkMassagesViewmodel(

    openGroupChatUseCase: ref.read(openGroupChatUseCaseProvider),
    markGroupMessagesAsSeenUseCase: ref.read(markGroupMessagesAsSeenUseCaseProvider),

    currentUserUid:currentUserUid, markMessagesAsSeenUseCase: markMessagesAsSeen,
  );
}
);

