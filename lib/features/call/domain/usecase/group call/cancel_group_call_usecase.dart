import '../../repository/call_repository.dart';

class UpdateGroupCallUseCase {
  final CallRepository repository;

  UpdateGroupCallUseCase(this.repository);

  Future<void> execute(String callId,String status,String groupId) async {
    await repository.updateGroupCallStatus(callId,status,groupId);
  }
}