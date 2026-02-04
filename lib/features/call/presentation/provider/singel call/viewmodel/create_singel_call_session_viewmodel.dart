


import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../profile/presentation/provider/block/usecases/is_blocked_privacy_usecase_provider.dart';
import '../../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../../states/singel call/singel_call_state.dart';
import '../../../viewmodel/singel call/create_singel_call_session_viewmodel.dart';
import '../../agora/usecases/providers.dart';
import '../usecase/providers.dart';

final CraeteSingleCallVMProvider = StateNotifierProvider<CreateSingelCallSessionViewmodel, SingelCallSessionState>((ref) {
  final currentUser = ref.watch(currentUserStreamProvider).value;
  if (currentUser == null) {
    throw Exception("Current user not available yet");
  }

  final createSingleCall = ref.watch(createSingleCallUseCaseProvider);
  final initializeEngineUseCase = ref.watch(initializeEngineUseCaseProvider);
  final joinChannelUseCase = ref.watch(joinChannelUseCaseProvider);
  final registerEventHandlersUseCase = ref.watch(registerEventHandlersUseCaseProvider);
  final isBlockedUseCase = ref.read(isBlockedUsersUseCaseProvider);

  return CreateSingelCallSessionViewmodel(
    createSingleCall: createSingleCall,
    initializeEngineUseCase: initializeEngineUseCase,
    joinChannelUseCase: joinChannelUseCase,
    registerEventHandlersUseCase: registerEventHandlersUseCase,

    currentUserUid: currentUser.uid,
    currentUserName: currentUser.name,
    currentProfile: currentUser.profile ?? "", isBlockedUsersUseCase: isBlockedUseCase,
  );
});
