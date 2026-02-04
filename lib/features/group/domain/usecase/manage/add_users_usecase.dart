
import '../../../../user/domain/entities/user_entity.dart';
import '../../repository/group_repository.dart';


class AddUsersToGroupUseCase {
  final IGroupRepository repository;

  AddUsersToGroupUseCase(this.repository);

  Future<void> execute({
    required List<UserEntity> selectedContacts,
    required String groupId,

  }) {
    const currentUserCountry = 'YE';

    return repository.addUsersToGroup(
        selectedContacts: selectedContacts, groupId: groupId, currentUserCountry:currentUserCountry);
  }
}

