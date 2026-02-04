    import 'dart:async';
    import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../group/domain/entities/group_entity.dart';
import '../../../../../../profile/domain/usecase/blocking/is_blocked_users_usecase.dart';
import '../../../../../../profile/domain/usecase/lock/Ischat_locked_usecase.dart';
import '../../../../../domain/entities/contact/contact_entities.dart';
import '../../../../../domain/usecase/contact/group/get_chat_group_usecase.dart';
import '../../../../../domain/usecase/contact/user/get_chat_contact_usecase.dart';
import '../../../../state/contact/information/get_chat_contact_state.dart';
import '../../../../state/contact/model/chat_list_item.dart';


    class GetChatContactViewModel extends StateNotifier<GetChatUserContacState> {
      final GetChatContactsUseCase getChatContactsUseCase;
      final String currentUserUid;
      final IsBlockedUsersUseCase isBlockedUsersUseCase;
      final GetChatGroupsUseCase getChatGroupsUseCase;
      StreamSubscription<List<GroupEntity>>? _groupsSubscription;
     final IsChatLockedUseCase isChatLockedUseCase;
      Stream<List<ChatContactEntity>>? _chatStream;
      StreamSubscription<List<ChatContactEntity>>? _subscription;

      GetChatContactViewModel({
        required this.getChatContactsUseCase,
        required this.currentUserUid,
        required this.isBlockedUsersUseCase,
        required this.getChatGroupsUseCase,
        required this.isChatLockedUseCase,

      }) : super(GetChatUserContacState());

      void getChatUsers() {
        state = state.copyWith(isLoading: true, error: null);

        _chatStream = getChatContactsUseCase(userId: currentUserUid);

        _subscription = _chatStream!.listen(
              (chatList) async {
            print(" Chats received: ${chatList.length}");

            List<ChatContactEntity> processedChats = [];

            for (var chat in chatList) {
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

              }
              else if (heBlocked) {
                print("User ${chat.contactId} has blocked me → profile hidden");
              //  processedChats.add(chat.copyWith(prof: heBlocked ? '' : chat.prof));

                  processedChats.add(chat.copyWith(prof: '',isLooked: isLocked));
              } else {
                processedChats.add(chat);

              }
            }

            state = state.copyWith(
              isLoading: false,
              contacts: processedChats,
            );
       //     _updateAllChats();

              },
          onError: (err) {
            print(" Error in chat stream: $err");
            state = state.copyWith(isLoading: false, error: err.toString());
          },
          onDone: () {
            print(" Chat stream closed");
            state = state.copyWith(isLoading: false);
          },
        );
      }
      void getChatuser() {
        state = state.copyWith(isLoading: true, error: null);

        _chatStream = getChatContactsUseCase(userId: currentUserUid);

        _subscription = _chatStream!.listen(
                (chatList) async {

            state = state.copyWith(
              isLoading: false,
              contacts: chatList,

            );
            _updateAllChats();

              },

          onError: (error) {
            state = state.copyWith(isLoading: false, error: error.toString());
          },
        );

      }
      void getChatGroups() {
        state = state.copyWith(isLoading: true, error: null);
        _groupsSubscription?.cancel();
        _groupsSubscription = getChatGroupsUseCase.call().listen(
              (groups) {
            state = state.copyWith(
              isLoading: false,
              groups: groups,

            );
            _updateAllChats();

          },

          onError: (error) {
            state = state.copyWith(isLoading: false, error: error.toString());
          },
        );

      }
      void removeContact(String contactId) {
        final updatedContacts = state.contacts.where((c) => c.contactId != contactId).toList();
        state = state.copyWith(
          contacts: updatedContacts,
        );
        _updateAllChats();
      }
      void _updateAllChats() {
        final list = <ChatListItem>[];

        list.addAll(
          state.contacts.map(
                (c) => ChatListItem(type: 'user', data: c),
          ),
        );

        list.addAll(
          state.groups.map(
                (g) => ChatListItem(type: 'group', data: g),
          ),
        );

        state = state.copyWith(allChats: list);
      }

      @override
      @override
      void dispose() {
        _subscription?.cancel();
        _groupsSubscription?.cancel();
        super.dispose();
      }

    }
