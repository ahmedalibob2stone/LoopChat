

import '../../entites/group call/group_call_entity.dart';
import '../../repository/call_repository.dart';

class GetIncomingGroupCallUseCase {
  final CallRepository repository;

  GetIncomingGroupCallUseCase(this.repository);

  Stream<GroupCallEntity?> execute(String currentUserId,String groupId) {

    return repository.getIncomingGroupCall(currentUserId,groupId);
  }
}
