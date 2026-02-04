
import '../../repository/call_repository.dart';

class AcceptCallUseCase {
  final CallRepository repository;
  AcceptCallUseCase(this.repository);

  Future<void> execute( String callId,String callerId, String receiverId,
      ) async {
    await repository.acceptCall(callId,callerId,receiverId);
  }
}
