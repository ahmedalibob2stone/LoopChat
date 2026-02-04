import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../../states/group call/group_call_state.dart';
import '../../../viewmodel/group call/group_call_session_viewmodel.dart';
import '../../agora/usecases/providers.dart';

import '../usecase/provider.dart';


final groupCallVMProvider = StateNotifierProvider<GroupCallSessionVM, GroupCallState>((ref) {
  final currentUser = ref.watch(currentUserStreamProvider).value;
  if (currentUser == null) {
    throw Exception("Current user not available yet");
  }


  final createGroupCall = ref.watch(createGroupCallUseCaseProvider);
  final getAgoraTokenUseCase = ref.watch(getAgoraTokenUseCaseProvider);
  final initializeEngineUseCase = ref.watch(initializeEngineUseCaseProvider);
  final joinChannelUseCase = ref.watch(joinChannelUseCaseProvider);
  final leaveChannelUseCase = ref.watch(leaveChannelUseCaseProvider);
  final releaseEngineUseCase = ref.watch(releaseEngineUseCaseProvider);
  final registerEventHandlersUseCase = ref.watch(registerEventHandlersUseCaseProvider);
  final acceptGroupCallUseCase = ref.watch(acceptGroupCallUseCaseProvider);
  final declineGroupCallUseCase = ref.watch(declineGroupCallUseCaseProvider);
  final updateGroupCallUseCase = ref.watch(updateGroupCallUseCaseProvider);

  return GroupCallSessionVM(
    createGroupCall: createGroupCall,
    getAgoraTokenUseCase: getAgoraTokenUseCase,
    initializeEngineUseCase: initializeEngineUseCase,
    joinChannelUseCase: joinChannelUseCase,
    leaveChannelUseCase: leaveChannelUseCase,
    releaseEngineUseCase: releaseEngineUseCase,
    registerEventHandlersUseCase: registerEventHandlersUseCase,
    acceptGroupCallUseCase: acceptGroupCallUseCase,
    declineGroupCallUseCase: declineGroupCallUseCase,
    currentUserUid: currentUser.uid,
    currentUserName: currentUser.name,
    currentProfile: currentUser.profile ?? "", updateGroupCallUseCase:updateGroupCallUseCase,
  );
});

