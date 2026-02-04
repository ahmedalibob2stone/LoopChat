import '../../repository/call_repository.dart';

class DeclineGroupCallUseCase {
  final CallRepository repository;

  DeclineGroupCallUseCase(this.repository);

  Future<void> execute(String callId, String userId,String groupId) async {
    final call = await repository.getGroupCallById(callId,groupId);
    if (call == null) return;

    final accepted = List<String>.from(call.acceptedMembers);
    final declined = List<String>.from(call.declinedMembers);

    accepted.remove(userId);
    if (!declined.contains(userId)) declined.add(userId);

    String status = call.status;
    if (accepted.length < 4) status = 'ended';

    await repository.updateGroupCallMembers(
      callId,
      acceptedMembers: accepted,
      declinedMembers: declined, GroupId: groupId,
    );
    await repository.updateGroupCallStatus(callId, status,groupId);
  }
}

