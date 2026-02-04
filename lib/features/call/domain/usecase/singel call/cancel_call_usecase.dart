import '../../repository/call_repository.dart';

  class CancelCallUseCase {
    final CallRepository repository;
    CancelCallUseCase(this.repository);

    Future<void> execute(String callId,String userId,String receiverId)
    async {
      await repository.cancelCall(callId,userId,receiverId,);
    }
  }
