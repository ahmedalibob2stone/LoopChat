
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../../states/group call/group_call_state.dart';
import '../../../viewmodel/group call/create_group_call_session_viewmodel.dart';
import '../../agora/usecases/providers.dart';
import '../usecase/provider.dart';

final craetGroupCallVMProvider = StateNotifierProvider<CreateGroupCallSessionViewmodel, GroupCallState>((ref) {
  final currentUser = ref.watch(currentUserStreamProvider).value;
  if (currentUser == null) {
    throw Exception("Current user not available yet");
  }
  final createGroupCall = ref.watch(createGroupCallUseCaseProvider);
  final initializeEngineUseCase = ref.watch(initializeEngineUseCaseProvider);
  final joinChannelUseCase = ref.watch(joinChannelUseCaseProvider);

  final registerEventHandlersUseCase = ref.watch(registerEventHandlersUseCaseProvider);


  return CreateGroupCallSessionViewmodel(
    createGroupCall: createGroupCall,
    initializeEngineUseCase: initializeEngineUseCase,
    joinChannelUseCase: joinChannelUseCase,
    registerEventHandlersUseCase: registerEventHandlersUseCase,

    currentUserUid: currentUser.uid,
    currentUserName: currentUser.name,
    currentProfile: currentUser.profile ?? "",
  );
});
