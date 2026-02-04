import '../../repository/agora_repository.dart';

class RegisterEventHandlersUseCase {
  final AgoraRepository repository;

  RegisterEventHandlersUseCase(this.repository);

  void execute({
    void Function(int uid)? onUserJoined,
    void Function(int uid)? onUserOffline,
    void Function(int uid)? onJoinSuccess,
    void Function(String error)? onError,
  }) {
    repository.registerEventHandlers(
      onUserJoined: onUserJoined,
      onUserOffline: onUserOffline,
      onJoinSuccess: onJoinSuccess,
      onError: onError,
    );
  }
}
