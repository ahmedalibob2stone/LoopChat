import '../../repositories/status/user_status_repository.dart';

  class GetUserOnlineStatusUseCase {
    final UserStatusRepository repository;

    GetUserOnlineStatusUseCase(this.repository);

    Stream<bool> call(String userId) {
      return repository.getUserOnlineStatusStream(userId);
    }
  }
