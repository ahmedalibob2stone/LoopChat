import '../../../../../group/domain/entities/group_entity.dart';
import '../../../../domain/entities/contact/contact_entities.dart';
import '../model/chat_list_item.dart';

class GetChatUserContacState {
  final bool isLoading;
  final String? error;
  final List<ChatContactEntity> contacts;
  final List<GroupEntity> groups;
  final List<ChatListItem> allChats;

  GetChatUserContacState({
    this.isLoading = false,
    this.error,
    this.contacts = const [],
    this.groups = const [],
    this.allChats = const [],

  });

  GetChatUserContacState copyWith({
    bool? isLoading,
    String? error,
    List<ChatContactEntity>? contacts,
    List<GroupEntity>? groups,
    List<ChatListItem>? allChats,

  }) {
    return GetChatUserContacState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      contacts: contacts ?? this.contacts,
      groups: groups ?? this.groups,
      allChats: allChats ?? this.allChats,


    );
  }


}
