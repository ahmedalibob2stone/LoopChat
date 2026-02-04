
import '../../../../../group/domain/entities/group_entity.dart';
import '../../../repository/contact/group/chat_group_contact_repository.dart';


class SearchGroupUseCase {
  final ChatGroupContactRepository repository;

  SearchGroupUseCase(this.repository);

  Stream<List<GroupEntity>> execute({required String searchName}) {
    return repository.searchGroup(searchName: searchName);
  }
}
