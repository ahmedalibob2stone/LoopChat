import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../group/domain/entities/group_entity.dart';
import '../../../../../../profile/domain/usecase/blocking/is_blocked_users_usecase.dart';
import '../../../../../../profile/domain/usecase/lock/Ischat_locked_usecase.dart';
import '../../../../../core/utilties/formatTime.dart';
import '../../../../../domain/entities/contact/contact_entities.dart';
import '../../../../../domain/entities/selected_chat.dart';
import '../../../../../domain/usecase/contact/group/archive_group_chat_usecase.dart';
import '../../../../../domain/usecase/contact/group/get_archived_groups_usecase.dart';
import '../../../../../domain/usecase/contact/group/get_unarchived_groups_usecase.dart';
import '../../../../../domain/usecase/contact/group/unarchive_group_chat_usecase.dart';
import '../../../../../domain/usecase/contact/user/archive_chat_usecase.dart';
import '../../../../../domain/usecase/contact/user/get_archived_chats_usecase.dart';
import '../../../../../domain/usecase/contact/user/get_unarchived_chats_use_case.dart';
import '../../../../../domain/usecase/contact/user/unarchive_chat_usecase.dart';
import '../../../../state/contact/archive/archive_chat_contact_state.dart';
import '../../../../state/contact/model/archived_chat_item.dart';

class ArchiveChatContactViewModel extends StateNotifier<ArchiveChatState> {
  final ArchiveChatUseCase archiveChatUseCase;
  final UnarchiveChatUseCase unarchiveChatUseCase;
  final ArchiveGroupChatUseCase archiveGroupChatUseCase;
  final UnarchiveGroupChatUseCase unarchiveGroupChatUseCase;
  final GetArchivedChatsUseCase getArchivedChatsUseCase;
  final GetArchivedGroupsUseCase getArchivedGroupsUseCase;
  final GetUnarchivedChatsUseCase getUnarchivedChatsUseCase;
  final GetUnarchivedGroupsUseCase getUnarchivedGroupsUseCase;
  final String currentUserUid;
  final IsBlockedUsersUseCase isBlockedUsersUseCase;
  StreamSubscription<List<ChatContactEntity>>? _contactSubscription;
  StreamSubscription<List<ChatContactEntity>>? _archivedSubscription;
  StreamSubscription<List<GroupEntity>>? _groupSubscription;
  StreamSubscription<List<GroupEntity>>? _archivedSubscription2;
  final IsChatLockedUseCase isChatLockedUseCase;
  ArchiveChatContactViewModel({
    required this.archiveChatUseCase,
    required this.unarchiveChatUseCase,
    required this.archiveGroupChatUseCase,
    required this.unarchiveGroupChatUseCase,
    required this.getArchivedChatsUseCase,
    required this.getArchivedGroupsUseCase,
    required this.getUnarchivedChatsUseCase,
    required this.getUnarchivedGroupsUseCase,
    required this.currentUserUid,
    required this.isBlockedUsersUseCase,
    required this.isChatLockedUseCase,
  }) : super(ArchiveChatState());


  final FormatTime _formatter = FormatTime();

  Future<void> archiveChat() async {
    if (state.selectedChats.isEmpty) return;

    state = state.copyWith(isArchiving: true, error: null);

    try {
      final futures = state.selectedChats.map((chat) {
        if (chat.isGroup) {
          return archiveGroupChatUseCase(groupId: chat.id);
        } else {
          return archiveChatUseCase(chat.id);
        }
      }).toList();

      await Future.wait(futures);

      await loadUnarchivedUserChats();
      await loadArchivedUserChats();
      await loadArchivedGroups();
      await loadUnarchivedGroups();

      state = state.copyWith(
        selectedChats: {},
        isArchiving: false,
      );

    } catch (e) {
      state = state.copyWith(error: "Failed Archiving");
    } finally {
      state = state.copyWith(isArchiving: false);
    }
  }


  Future<void> unarchiveChat() async {
    state = state.copyWith(isUnarchiving: true, error: null);

    try {
      final futures = state.selectedChats.map((chat) {
        if (chat.isGroup) {
          return unarchiveGroupChatUseCase(groupId: chat.id);
        } else {
          return unarchiveChatUseCase(chat.id);
        }
      }).toList();

      await Future.wait(futures);

      await loadUnarchivedUserChats();
      await loadArchivedUserChats();
      await loadArchivedGroups();
      await  loadUnarchivedGroups();
      state = state.copyWith(

        selectedChats: {},
        isUnarchiving: false,
      );
    } catch (e) {
      state = state.copyWith(error:"Failed UnArchiving");
    } finally {
      state = state.copyWith(isUnarchiving: false);
    }
  }
  void toggleSelection(SelectedChat chat) {
    final newSet = {...state.selectedChats};
    if (newSet.contains(chat)) newSet.remove(chat);
    else newSet.add(chat);
    state = state.copyWith(selectedChats: newSet);
  }

  void clearSelection() => state = state.copyWith(selectedChats: {});


  Future<void> loadUnarchivedUserChats() async {
    state = state.copyWith(isLoading: true, error: null,);
    _contactSubscription?.cancel();

    _contactSubscription = getUnarchivedChatsUseCase().listen(
          (contacts) async {
        List<ChatContactEntity> processedChats = [];

        for (var chat in contacts) {
          final isLocked = await isChatLockedUseCase.call(chat.contactId);
          if (isLocked) {
            print(" Chat with ${chat.contactId} is locked → hidden from list");


            continue;
          }

          final blockedMap = await isBlockedUsersUseCase.isBlocked(
            otherUserId: chat.contactId,
          );

          final iBlocked = blockedMap['iBlocked'] ?? false;
          final heBlocked = blockedMap['heBlocked'] ?? false;

          if (iBlocked) {
            processedChats.add(chat);
          } else if (heBlocked) {
            print(" User ${chat.contactId} has blocked me → profile hidden");

            processedChats.add(chat.copyWith(prof:'',isLooked: isLocked));

          } else {
            processedChats.add(chat);
          }

        }

        state = state.copyWith(
          isLoading: false,
          contacts: processedChats,


        );
      },
      onError: (error) {
        state = state.copyWith(isLoading: false, error: error.toString());
      },
    );
  }




  Future<void> loadArchivedGroups() async {
    _archivedSubscription2?.cancel();

    _archivedSubscription2 = getArchivedGroupsUseCase().listen(
          (groups) {
        final items = groups.map(
              (g) => ArchivedChatItem(
            id: g.groupId,
            isGroup: true,
            name: g.name,
            lastMessage: g.lastMessage,
            time: DateTime.fromMillisecondsSinceEpoch(g.timeSent),
            profilePic: g.groupPic,
          ),
        ).toList();

        _updateArchivedChats(items);
      },
    );
  }
  void _updateArchivedChats(List<ArchivedChatItem> newItems) {
    final current = state.archivedChats;
    final merged = {
      for (var c in [...current, ...newItems]) c.id: c,
    }.values.toList();

    state = state.copyWith(archivedChats: merged, isLoading: false);
  }


  Future<void> loadUnarchivedGroups() async {
    _groupSubscription?.cancel();
    _groupSubscription = getUnarchivedGroupsUseCase().listen(
          (groups) {
        state = state.copyWith(groups: groups);
      },
      onError: (error) {
        state = state.copyWith(error: error.toString());
      },
    );
  }
  Future<void> loadArchivedUserChats() async {
    state = state.copyWith(isLoading: true);

    _archivedSubscription?.cancel();

    _archivedSubscription = getArchivedChatsUseCase().listen(
          (contacts) async {
        final items = await Future.wait(
          contacts.map((c) async {
            final blockedMap = await isBlockedUsersUseCase.isBlocked(
              otherUserId: c.contactId,
            );
            final isLocked = await isChatLockedUseCase.call(c.contactId);
            if (isLocked) {
              print(" Chat with ${c.contactId} is locked → hidden from list");
              return contacts;
            }
            final iBlocked = blockedMap['iBlocked'] ?? false;

            final heBlocked = blockedMap['heBlocked'] ?? false;

            return ArchivedChatItem(
              id: c.contactId,
              isGroup: false,
              name: c.name,
              lastMessage: c.lastMessage,
              time: c.time,
              profilePic: heBlocked ? '' : c.prof,
              iBlocked: iBlocked,
              heBlocked: heBlocked,
              isLocked: isLocked,

            );
          }),
        );

        state = state.copyWith(isLoading:false,
          archivedChats: [
            ...state.archivedChats.where((e) => e.isGroup),
            ...items.whereType<ArchivedChatItem>(),
          ],
        );
      },
    );
  }

  Future<void> loadArchivedChatsGroup() async {
    state = state.copyWith(isLoading: true);
    _archivedSubscription2?.cancel();
    _archivedSubscription2 = getArchivedGroupsUseCase().listen(
          (groups) {
        final items = groups.map((g) => ArchivedChatItem(
          id: g.groupId,
          isGroup: true,
          name: g.name,
          lastMessage: g.lastMessage,
          time: DateTime.fromMillisecondsSinceEpoch(g.timeSent),
          profilePic: g.groupPic,
        )).toList();

        state = state.copyWith(isLoading: false,        archivedChats: [
          ...state.archivedChats.where((e) => !e.isGroup),
          ...items,
        ],);
      },
      onError: (e) => state = state.copyWith(isLoading: false, error: e.toString()),
    );
  }
  List<ArchivedChatItem> get allArchivedChats {
    final merged = {
      for (var c in state.archivedChats) c.id: c,

    }.values.toList();

    return merged;
  }
  // داخل ArchiveChatContactViewModel (أضفه كـ method / getter)
  List<Map<String, dynamic>> get archivedAsItems {
    return state.archivedChats.map((raw) {
      return {
        'type': raw.isGroup ? 'group' : 'user',
        'data': raw, // raw هو ArchivedChatItem
      };
    }).toList();
  }
  String formatTime(DateTime time) {
    return _formatter.formatTimeForUI(time);
  }
  @override
  void dispose() {
    _contactSubscription?.cancel();
    _archivedSubscription?.cancel();
    _groupSubscription?.cancel();
    _archivedSubscription2?.cancel();
    super.dispose();
  }
}