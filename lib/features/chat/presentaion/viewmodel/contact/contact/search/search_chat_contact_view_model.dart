import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../../group/domain/entities/group_entity.dart';
import '../../../../../domain/entities/contact/contact_entities.dart';
import '../../../../../domain/usecase/contact/group/search_group_usecase.dart';
import '../../../../../domain/usecase/contact/user/search_contact_usecase.dart';
import '../../../../state/contact/search/search_chat_user_contact_state.dart';
class SearchChatUserContactViewModel extends StateNotifier<SearchChatContactState> {
  final SearchContactUseCase searchContactUseCase;
  final SearchGroupUseCase searchGroupUseCase;
  StreamSubscription<List<ChatContactEntity>>? _contactSubscription;
  StreamSubscription<List<ChatContactEntity>>? _archivedSubscription;
  StreamSubscription<List<GroupEntity>>? _groupsSubscription;
  StreamSubscription<List<GroupEntity>>? _archivedSubscription2;
  SearchChatUserContactViewModel({
    required this.searchContactUseCase,
    required this.searchGroupUseCase,
  }) : super(SearchChatContactState());

  void searchContacts(String query) {
    state = state.copyWith(isSearching: true, contacts: [], error: null);
    _contactSubscription?.cancel();
    _contactSubscription = searchContactUseCase.execute(query).listen(
          (contacts) {
        state = state.copyWith(isSearching: false, contacts: contacts);
      },
      onError: (error) {
        state = state.copyWith(isSearching: false, error: error.toString());
      },
    );
  }
  void searchGroups(String query) {
    state = state.copyWith(isSearching: true, error: null);
    _groupsSubscription?.cancel();
    _groupsSubscription = searchGroupUseCase.execute(searchName: query).listen(
          (groups) {
        state =
            state.copyWith(isSearching: false, groups: groups);
      },
      onError: (error) {
        state = state.copyWith(isSearching: false, error: error.toString());
      },
    );
  }
  @override
  void dispose() {
    _contactSubscription?.cancel();
    _archivedSubscription?.cancel();
    _groupsSubscription?.cancel();
    _archivedSubscription2?.cancel();
    super.dispose();
  }
}
