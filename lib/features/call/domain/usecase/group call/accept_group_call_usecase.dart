import '../../repository/call_repository.dart';

class AcceptGroupCallUseCase {
  final CallRepository repository;

  AcceptGroupCallUseCase(this.repository);

  Future<void> execute(String callId, String userId,String groupId) async {
    final call = await repository.getGroupCallById(callId,groupId);
    if (call == null) return;

    final accepted = List<String>.from(call.acceptedMembers);
    final declined = List<String>.from(call.declinedMembers);

    if (accepted.length >= 8) return;

    if (!accepted.contains(userId)) accepted.add(userId);
    declined.remove(userId);

    String status = call.status;
    if (accepted.length >= 4) status = 'connected';

    await repository.updateGroupCallMembers(
      callId,
      acceptedMembers: accepted,
      declinedMembers: declined, GroupId: groupId,
    );
    await repository.updateGroupCallStatus(callId, status,groupId);
  }
}
