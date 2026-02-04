import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../../../domain/entites/group call/group_call_entity.dart';
import '../usecase/provider.dart';
final incomingCallGroupStreamProvider = StreamProvider.autoDispose
    .family<GroupCallEntity?, String>((ref, groupId) {
  final getIncomingCallUseCase = ref.watch(getIncomingGroupCallUseCaseProvider);
  final currentUser = ref.watch(currentUserStreamProvider).value;

  if (currentUser == null) return const Stream.empty();

  return getIncomingCallUseCase.execute(currentUser.uid, groupId);
});
