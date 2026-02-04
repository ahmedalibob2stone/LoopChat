import '../../repositories/status/user_status_repository.dart';

class GetUserLastSeenUseCase {
  final UserStatusRepository repository;

  GetUserLastSeenUseCase(this.repository);

  Stream<String> call(String userId) {
    return repository.getUserLastSeenStream( userId);
  }
}
