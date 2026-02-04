


import '../../../repository/contact/group/chat_group_contact_repository.dart';

class MarkGroupMessagesAsSeenUseCase {
  final ChatGroupContactRepository repository;

  MarkGroupMessagesAsSeenUseCase(this.repository);

  Future<void> execute({
    required String groupId,
    required String uid,
  }) async {

    await repository.markGroupMessagesAsSeen(groupId: groupId, uid: uid);
  }
}

