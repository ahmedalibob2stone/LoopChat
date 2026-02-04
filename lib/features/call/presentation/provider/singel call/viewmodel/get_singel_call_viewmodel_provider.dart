

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../../viewmodel/singel call/get_singel_call_viewmodel.dart';
import '../usecase/providers.dart';

final singleCallListenerProvider = StateNotifierProvider<SingleCallListenerVM, getSingleCallState>((ref) {
  final currentUserId = ref.watch(currentUserStreamProvider).value?.uid ?? '';
  final getIncomingCallUseCase = ref.watch(getIncomingCallUseCaseProvider);
  return SingleCallListenerVM(
    getIncomingCallUseCase: getIncomingCallUseCase,
    currentUserId: currentUserId,
  );
});