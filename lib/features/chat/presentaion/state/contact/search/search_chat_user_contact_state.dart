
import '../../../../../group/domain/entities/group_entity.dart';
import '../../../../domain/entities/contact/contact_entities.dart';

class SearchChatContactState {
  final bool isSearching;
  final List<ChatContactEntity> contacts;
  final String? error;
  final List<GroupEntity> groups;
  SearchChatContactState({
    this.isSearching = false,
    this.contacts = const [],
    this.error,
    this.groups= const [],
  });

  SearchChatContactState copyWith({
    bool? isSearching,
    List<ChatContactEntity>? contacts,
    String? error,
    final List<GroupEntity>? groups,

  }) {
    return SearchChatContactState(
      isSearching: isSearching ?? this.isSearching,
      contacts: contacts ?? this.contacts,
      error: error,
      groups: groups ?? this.groups,

    );
  }

}
