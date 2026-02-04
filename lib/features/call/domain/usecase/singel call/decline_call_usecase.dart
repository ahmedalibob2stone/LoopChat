import '../../repository/call_repository.dart';

class DeclineCallUseCase {
  final CallRepository repository;
  DeclineCallUseCase(this.repository);

  Future<void> execute(String callId, String callerId, String receiverId,
      ) async {
    await repository.declineCall(callId,callerId,receiverId);
  }
}
