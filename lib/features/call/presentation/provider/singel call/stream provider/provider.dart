

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../../../domain/entites/singel call/single_call_entity.dart';
import '../usecase/providers.dart';

final incomingCallStreamProvider = StreamProvider.autoDispose<SingleCallEntity?>((ref) {
  final getIncomingCallUseCase = ref.watch(getIncomingCallUseCaseProvider);

  final currentUser = ref.watch(currentUserStreamProvider).value;
  if (currentUser == null) {
    throw Exception("Current user not available yet");
  }
  final currentUserId = currentUser.uid;

  return getIncomingCallUseCase(currentUserId);
});

