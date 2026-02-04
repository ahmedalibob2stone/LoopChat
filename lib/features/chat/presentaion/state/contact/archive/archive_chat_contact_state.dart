import '../../../../../group/domain/entities/group_entity.dart';
import '../../../../domain/entities/contact/contact_entities.dart';
import '../../../../domain/entities/selected_chat.dart';
import '../model/archived_chat_item.dart';
class ArchiveChatState {
  final bool isLoading;
  final bool isArchiving;
  final bool isUnarchiving;
  final String? error;
  final List<ChatContactEntity> contacts;
  final List<GroupEntity> groups;
  final List<ArchivedChatItem> archivedChats;
  final Set<SelectedChat> selectedChats;
  ArchiveChatState({
    this.isLoading = false,
    this.isArchiving = false,
    this.isUnarchiving = false,
    this.error,
    this.contacts = const [],
    this.groups = const [],
    this.archivedChats = const [],
    this.selectedChats = const {},
  });
  ArchiveChatState copyWith({
    bool? isLoading,
    bool? isArchiving,
    bool? isUnarchiving,
    String? error,
    List<GroupEntity>? groups,
    List<GroupEntity>? archivedGroups,
    List<ArchivedChatItem>? archivedChats,
    Set<SelectedChat>? selectedChats,
    List<ChatContactEntity>? contacts,

  }) {
    return ArchiveChatState(
      isLoading: isLoading ?? this.isLoading,
      isArchiving: isArchiving ?? this.isArchiving,
      isUnarchiving: isUnarchiving ?? this.isUnarchiving,
      error: error,
      archivedChats: archivedChats ?? this.archivedChats,
      selectedChats: selectedChats ?? this.selectedChats,
      contacts: contacts ?? this.contacts,

    );
  }

  factory ArchiveChatState.initial() => ArchiveChatState();
}
