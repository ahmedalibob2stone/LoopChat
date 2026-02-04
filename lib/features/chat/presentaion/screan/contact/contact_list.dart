import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/routes/page_routes.dart';
import '../../../domain/entities/selected_chat.dart';
import '../../provider/contact/viewmodel/archive_chat_contact_viewmodel_provider.dart';
import '../../provider/contact/viewmodel/delet_chat_contact_viewmodel_provider.dart';
import '../../provider/contact/viewmodel/get_chat_contact_viewmodel_provider.dart';
import '../../provider/contact/viewmodel/mark_massages_viewmodel_provider.dart';
import '../../provider/contact/viewmodel/search_chat_contact_viewmodel_provider.dart';
import '../../widgets/archive titel/archive_titel_widget.dart';

class ContactList extends ConsumerStatefulWidget {
  const ContactList({
    Key? key,
    required this.searchName,
    required this.isShowUser,
    required this.selectedContacts,
    required this.toggleSelection,
  }) : super(key: key);

  final String searchName;
  final bool isShowUser;
  final Set<SelectedChat> selectedContacts;
  final void Function(String id, bool isGroup) toggleSelection;

  @override
  ConsumerState<ContactList> createState() => _ContactListState();
}

class _ContactListState extends ConsumerState<ContactList> {
  //bool isSelectionMode = false;

  void _toggleSelection(SelectedChat chat) {
    final archiveVM = ref.read(archiveChatContactViewModelProvider.notifier);
    final deleteVM = ref.read(deleteChatContactViewModelProvider.notifier);

    archiveVM.toggleSelection(chat);
    deleteVM.toggleSelection(chat);

    final archiveState = ref.read(archiveChatContactViewModelProvider);
    final deleteState = ref.read(deleteChatContactViewModelProvider);


    archiveState.selectedChats.isNotEmpty ||
        deleteState.selectedChats.isNotEmpty;

  }



  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;



      if (widget.searchName.isNotEmpty) {
        if (widget.isShowUser) {
          ref.read(searchChatContactViewModelProvider.notifier).searchContacts(widget.searchName);
        } else {
          ref.read(searchChatContactViewModelProvider.notifier).searchGroups(widget.searchName);
        }
      } else {

        ref.read(archiveChatContactViewModelProvider.notifier).loadUnarchivedUserChats();
        ref.read(archiveChatContactViewModelProvider.notifier).loadUnarchivedGroups();
        ref.read(getChatContactViewModelProvider.notifier).getChatGroups();
        ref.read(getChatContactViewModelProvider.notifier).getChatUsers();
      }

      // await ref.read(getAppContactsViewModelProvider.notifier).loadAppContacts();
      if (!mounted) return;
    });
  }
  @override
  Widget build(BuildContext context) {

    final State=ref.watch(getChatContactViewModelProvider.notifier);
    final archiveState = ref.watch(archiveChatContactViewModelProvider);
    final deleteState  = ref.watch(deleteChatContactViewModelProvider);
    final markMassageAsAssen  = ref.watch(markMassageAsAssenViewModelProvider.notifier);
    final isSelectionMod = archiveState.selectedChats.isNotEmpty ||
        deleteState.selectedChats.isNotEmpty;
    final groupState = ref.watch(getChatContactViewModelProvider);

    final currentUserUid = State.currentUserUid;
    if (currentUserUid == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final selectedCount = archiveState.selectedChats.isNotEmpty
        ? archiveState.selectedChats.length
        : deleteState.selectedChats.length;

    return Scaffold(


      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;
          final avatarRadius = isMobile ? 24.0 : 36.0;
          final titleFontSize = isMobile ? 16.0 : 22.0;
          final subtitleFontSize = isMobile ? 12.0 : 16.0;
          final timeFontSize = isMobile ? 11.0 : 14.0;

          List<dynamic> allChats = [];

          if (archiveState.contacts.isNotEmpty) {
            allChats.addAll(archiveState.contacts.map((c) => {'type': 'user', 'data': c}));
          }

          if (groupState.groups.isNotEmpty) {
            allChats.addAll(groupState.groups.map((g) => {'type': 'group', 'data': g}));
          }

          if (allChats.isEmpty) {
            return const Center(child: Text('No chats available'));
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 2.0),
            itemCount: allChats.length + 1,
            itemBuilder: (context, index) {
              if (index == 0)
                return ArchiveTitelWidget(isSelectionMode: isSelectionMod,
                  selectedCount: selectedCount,
                  onClearSelection: () {
                    ref.read(archiveChatContactViewModelProvider.notifier).clearSelection();
                    ref.read(deleteChatContactViewModelProvider.notifier).clearSelection();

                  },
                  onArchive: () async{

                    await ref.read(archiveChatContactViewModelProvider.notifier).
                    archiveChat();


                  }, onDelete: ()async {
                    await ref.read(deleteChatContactViewModelProvider.notifier).deleteSelectedChats();

                  }, onOpenArchiveScreen: () {
                    Navigator.pushNamed(context, PageRouter.archiveScreen);

                  },

                );

              final chatItem = allChats[index - 1];
              final type = chatItem['type'];
              final data = chatItem['data'];

              if (type == 'user') {
                final chatContact = data;


                final isSelected =
                    archiveState.selectedChats.contains(
                      SelectedChat(id: chatContact.contactId, isGroup: false),
                    ) ||
                        deleteState.selectedChats.contains(
                          SelectedChat(id: chatContact.contactId, isGroup: false),
                        );

                final showUnreadCount = chatContact.unreadMessageCount > 0 &&
                    chatContact.receiverId == currentUserUid;
                // if (chatContact.isLocked) return const SizedBox.shrink();

                return InkWell(
                  onLongPress: () {
                    _toggleSelection(
                      SelectedChat(id: chatContact.contactId, isGroup: false),
                    );
                  },
                  onTap: () {
                    if (isSelectionMod) {
                      _toggleSelection(
                        SelectedChat(id: chatContact.contactId, isGroup: false),
                      );
                      return;
                    }
                    markMassageAsAssen
                        .markChatUserMessagesAsSeen(
                        receiverId:  chatContact.contactId
                    );


                   //  if (!chatContact.isLocked)
                    Navigator.pushNamed(
                      context,
                      PageRouter.MobileChatScreen,
                      arguments: {
                        'name': chatContact.name,
                        'uid': chatContact.contactId,
                        'isGroupChat': false,
                        'profilePic': chatContact.prof,
                      } ,
                    );

                  },

                  child: Container(
                    color: isSelected ? Colors.blue.withOpacity(0.5) : Colors.transparent,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.grey.withOpacity(0.3),
                        radius: avatarRadius,
                        backgroundImage: chatContact.prof.isNotEmpty
                            ? CachedNetworkImageProvider(chatContact.prof)
                            : null,
                        child: chatContact.prof==''
                            ? const Icon(Icons.person, size: 30, color: Colors.white)
                            : null,
                      ),
                      title: Text(chatContact.name, style: TextStyle(fontSize: titleFontSize)),
                      subtitle: Text(
                        chatContact.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: subtitleFontSize),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            DateFormat.Hm().format(chatContact.time),
                            style: TextStyle(fontSize: timeFontSize, color: Colors.black),
                          ),
                          if (showUnreadCount)
                            CircleAvatar(
                              radius: 10,
                              backgroundColor: AppColors.kkPrimaryColor,
                              child: Text(
                                '${chatContact.unreadMessageCount}',
                                style: const TextStyle(color: Colors.white, fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              } else {
                final groupData = data;

                final isSelected =
                    archiveState.selectedChats.contains(
                      SelectedChat(id: groupData.groupId, isGroup: true),
                    ) ||
                        deleteState.selectedChats.contains(
                          SelectedChat(id: groupData.groupId, isGroup: true),
                        );

                final uid = State.currentUserUid;
                final unreadCount = uid != null
                    ? (groupData.unreadMessageCount[uid] ?? 0)
                    : 0;
                return InkWell(
                  onLongPress: () {
                    _toggleSelection(
                      SelectedChat(id: groupData.groupId, isGroup: true),
                    );
                  },
                  onTap: () {
                    if (isSelectionMod) {
                      _toggleSelection(
                        SelectedChat(id: groupData.groupId, isGroup: true),
                      );

                      return;
                    }else {
                      markMassageAsAssen
                          .markGroupMessagesAsSeen(
                        groupId: groupData.groupId,
                        //   uid: State.currentUserUid
                      );

                      Navigator.pushNamed(
                        context,
                        PageRouter.MobileChatScreen,
                        arguments: {
                          'name': groupData.name,
                          'uid': groupData.groupId,
                          'isGroupChat': true,
                          'profilePic': groupData.groupPic,

                        },
                      );
                    }
                  },
                  child: Container(
                    color: isSelected ? Colors.blue.withOpacity(0.5) : Colors.transparent,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.grey.withOpacity(0.3),
                        radius: avatarRadius,
                        backgroundImage: groupData.groupPic.isNotEmpty
                            ? CachedNetworkImageProvider(groupData.groupPic)
                            : null,
                        child: groupData.groupPic.isEmpty
                            ? const Icon(Icons.group, size: 30, color: Colors.white)
                            : null,
                      ),
                      title: Text(groupData.name, style: TextStyle(fontSize: titleFontSize)),
                      subtitle: Text(
                        groupData.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: subtitleFontSize),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            DateFormat.Hm().format(
                              DateTime.fromMillisecondsSinceEpoch(groupData.timeSent),
                            ),
                            style: TextStyle(fontSize: timeFontSize),
                          ),
                          if (unreadCount > 0)
                            CircleAvatar(
                              radius: 10,
                              backgroundColor: AppColors.kkPrimaryColor,
                              child: Text(
                                '$unreadCount',
                                style: const TextStyle(color: Colors.white, fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }
}