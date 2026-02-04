import '../../repository/chat lock/chat_lock_repository.dart';

class AuthenticateUseCase {
  final ChatLockRepository repository;
  AuthenticateUseCase(this.repository);
  Future<bool> call() => repository.authenticate();
}
