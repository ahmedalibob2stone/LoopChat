import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/usecase/disappearing message/get_disappearing_message_usecase.dart';
import '../../../../domain/usecase/disappearing message/set_disappearing_message_usecase.dart';
import '../repository/provider.dart';

final getDisappearingMessageUseCaseProvider = Provider<GetDisappearingMessageUseCase>((ref) {
  final repo = ref.read(disappearingMessageRepositoryProvider);
  return GetDisappearingMessageUseCase(repo);
});

final setDisappearingMessageUseCaseProvider = Provider<SetDisappearingMessageUseCase>((ref) {
  final repo = ref.read(disappearingMessageRepositoryProvider);
  return SetDisappearingMessageUseCase(repo);
});