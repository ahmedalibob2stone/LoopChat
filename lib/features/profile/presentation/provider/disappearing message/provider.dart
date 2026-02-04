import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/profile/presentation/provider/disappearing%20message/usecases/provider.dart';

import '../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../viewmodel/disappearing message/disappearing_message_viewmodel.dart';

final disappearingMessageControllerProvider = StateNotifierProvider.autoDispose<
    DisappearingMessageController, DisappearingMessageState>((ref) {
  final getUseCase = ref.read(getDisappearingMessageUseCaseProvider);
  final setUseCase = ref.read(setDisappearingMessageUseCaseProvider);
  final currentUser = ref.watch(currentUserStreamProvider).value;
  final currentUserId = currentUser?.uid ?? '';
  return DisappearingMessageController(ref, getUseCase, setUseCase,currentUserId);
});