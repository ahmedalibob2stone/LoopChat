import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/usecase/agora/get_agora_token_ussecase.dart';
import '../../../../domain/usecase/agora/initialize_engine_usecase.dart';
import '../../../../domain/usecase/agora/join_channel_usecase.dart';
import '../../../../domain/usecase/agora/leave_channel_usecase.dart';
import '../../../../domain/usecase/agora/register_eventhandel_usecase.dart';
import '../../../../domain/usecase/agora/release_engine_usecase.dart';
import '../repository/provider.dart';

final initializeEngineUseCaseProvider = Provider<InitializeEngineUseCase>((ref) {
  final repository = ref.read(agoraRepositoryProvider);
  return InitializeEngineUseCase(repository);
});
final getAgoraTokenUseCaseProvider = Provider<GetAgoraTokenUseCase>((ref) {
  final repository = ref.read(agoraRepositoryProvider);
  return GetAgoraTokenUseCase(repository);
});
final joinChannelUseCaseProvider = Provider<JoinChannelUseCase>((ref) {
  final repository = ref.read(agoraRepositoryProvider);
  return JoinChannelUseCase(repository);
});
final leaveChannelUseCaseProvider = Provider<LeaveChannelUseCase>((ref) {
  final repository = ref.read(agoraRepositoryProvider);
  return LeaveChannelUseCase(repository);
});


final releaseEngineUseCaseProvider = Provider<ReleaseEngineUseCase>((ref) {
  final repository = ref.read(agoraRepositoryProvider);
  return ReleaseEngineUseCase(repository);
});
final registerEventHandlersUseCaseProvider = Provider<RegisterEventHandlersUseCase>((ref) {
  final repository = ref.read(agoraRepositoryProvider);
  return RegisterEventHandlersUseCase(repository);
});
