import '../../repository/agora_repository.dart';

class ReleaseEngineUseCase {
  final AgoraRepository repository;

  ReleaseEngineUseCase(this.repository);

  Future<void> execute() {
    return repository.release();
  }
}
