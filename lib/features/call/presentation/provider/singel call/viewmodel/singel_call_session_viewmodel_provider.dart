import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../../states/singel call/singel_call_state.dart';
import '../../../viewmodel/singel call/singel_call_session_viewmodel.dart';
import '../../agora/usecases/providers.dart';

import '../usecase/providers.dart';


final singleCallVMProvider = StateNotifierProvider<SingleCallVM, SingelCallSessionState>((ref) {
  final currentUser = ref.watch(currentUserStreamProvider).value;
  if (currentUser == null) {
    throw Exception("Current user not available yet");
  }

  final getAgoraTokenUseCase = ref.watch(getAgoraTokenUseCaseProvider);
  final joinChannelUseCase = ref.watch(joinChannelUseCaseProvider);
  final leaveChannelUseCase = ref.watch(leaveChannelUseCaseProvider);
  final releaseEngineUseCase = ref.watch(releaseEngineUseCaseProvider);
  final registerEventHandlersUseCase = ref.watch(registerEventHandlersUseCaseProvider);
  final acceptCallUseCase = ref.watch(acceptCallUseCaseProvider);
  final declineCallUseCase = ref.watch(DeclineCallUseCaseProvider);
  final cancelCallUseCase = ref.watch(cancelCallUseCaseProvider);

  return SingleCallVM(
    getAgoraTokenUseCase: getAgoraTokenUseCase,
    joinChannelUseCase: joinChannelUseCase,
    leaveChannelUseCase: leaveChannelUseCase,
    releaseEngineUseCase: releaseEngineUseCase,
    registerEventHandlersUseCase: registerEventHandlersUseCase,
    acceptCallUseCase: acceptCallUseCase,
    declineCallUseCase: declineCallUseCase,
    cancelCallUseCase: cancelCallUseCase,
    currentUserUid: currentUser.uid,
    currentUserName: currentUser.name,
    currentProfile: currentUser.profile ?? "",
  );
});
