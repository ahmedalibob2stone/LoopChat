import '../../repository/agora_repository.dart';

class LeaveChannelUseCase {
  final AgoraRepository repository;

  LeaveChannelUseCase(this.repository);

  Future<void> execute() {
    return repository.leaveChannel();
  }
}
