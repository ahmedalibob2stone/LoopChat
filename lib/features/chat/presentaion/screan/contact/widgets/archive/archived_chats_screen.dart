import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../../core/constants/app_colors.dart';
import '../../../../../../../core/routes/page_routes.dart';
import '../../../../../domain/entities/selected_chat.dart';
import '../../../../provider/contact/viewmodel/archive_chat_contact_viewmodel_provider.dart';
import '../../../../provider/contact/viewmodel/mark_massages_viewmodel_provider.dart';

class ArchivedChatsScreen extends ConsumerStatefulWidget {
  const ArchivedChatsScreen({super.key});

  @override
  ConsumerState<ArchivedChatsScreen> createState() =>
      _ArchivedChatsScreenState();
}

class _ArchivedChatsScreenState extends ConsumerState<ArchivedChatsScreen> {
  void _toggleSelection(SelectedChat chat) {
    final archiveVM =
    ref.read(archiveChatContactViewModelProvider.notifier);
    archiveVM.toggleSelection(chat);
  }

  Future<void> _unarchiveSelectedChats() async {
    final archiveVM =
    ref.read(archiveChatContactViewModelProvider.notifier);
    await archiveVM.unarchiveChat();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(archiveChatContactViewModelProvider.notifier)
          .loadArchivedUserChats();
      ref
          .read(archiveChatContactViewModelProvider.notifier)
          .loadArchivedChatsGroup();
    });
  }

  void _openChat({
    required bool isGroup,
    required dynamic data,
  }) {
    final String profilePic = data.profilePic ?? '';

    if (!isGroup) {
      Navigator.pushNamed(
        context,
        PageRouter.MobileChatScreen,
        arguments: {
          'name': data.name,
          'uid': data.id,
          'isGroupChat': false,
          'profilePic': profilePic,
        },
      );
    } else {
      ref
          .read(markMassageAsAssenViewModelProvider.notifier)
          .markGroupMessagesAsSeen(groupId: data.id);

      Navigator.pushNamed(
        context,
        PageRouter.MobileChatScreen,
        arguments: {
          'name': data.name,
          'uid': data.id,
          'isGroupChat': true,
          'profilePic': profilePic,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final archiveState = ref.watch(archiveChatContactViewModelProvider);
    final archiveVM =
    ref.watch(archiveChatContactViewModelProvider.notifier);

    final isSelectionMode = archiveState.selectedChats.isNotEmpty;

    if (archiveState.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final allArchivedChats =
        ref.watch(archiveChatContactViewModelProvider.notifier).archivedAsItems;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isSelectionMode
              ? '${archiveState.selectedChats.length} selected'
              : 'Archived Chats',
          style: const TextStyle(color: Colors.white),
        ),
        leading: isSelectionMode
            ? IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: archiveVM.clearSelection,
        )
            : IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (isSelectionMode)
            IconButton(
              icon: const Icon(Icons.unarchive, color: Colors.white),
              onPressed: _unarchiveSelectedChats,
            ),

        ],
        backgroundColor:AppColors.kkPrimaryColor,
        centerTitle: true,
        elevation: 5,
      ),
      body: allArchivedChats.isEmpty
          ? const Center(
        child: Text(
          'No archived chats',
          style: TextStyle(
              fontSize: 16,
              color: Colors.black,
              fontWeight: FontWeight.bold),
        ),
      )
          : ListView.builder(
        itemCount: allArchivedChats.length,
        itemBuilder: (context, index) {
          final item = allArchivedChats[index];

          final String type = item['type'] as String;
          final dynamic data = item['data'];

          final bool isGroup = type == 'group';
          final String id = data.id ?? '';
          final String name = data.name ?? '';
          final String profilePic = data.profilePic ?? '';
          final String lastMessage = data.lastMessage ?? '';
          final DateTime time = data.time ?? DateTime.now();

          final isSelected = archiveState.selectedChats
              .contains(SelectedChat(id: id, isGroup: isGroup));
         
          return GestureDetector(
            onLongPress: () {
              _toggleSelection(SelectedChat(id: id, isGroup: isGroup));
            },
            onTap: () {
              if (isSelectionMode) {
                _toggleSelection(SelectedChat(id: id, isGroup: isGroup));
              } else {
                _openChat(isGroup: isGroup, data: data);
              }
            },
            child: Container(
              decoration: BoxDecoration(
                color: isSelected ? Colors.blue.withOpacity(0.2) : null,
                border: const Border(
                  bottom: BorderSide(color: Colors.grey, width: 0.2),
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  radius: 25,
                  backgroundImage: profilePic.isNotEmpty
                      ? NetworkImage(profilePic)
                      : null,
                  backgroundColor: Colors.grey.shade400,
                  child: profilePic.isEmpty
                      ? Icon(
                    isGroup ? Icons.group : Icons.person,
                    color: Colors.white,
                  )
                      : null,
                ),
                title: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.grey),
                ),
                trailing: Text(
                        archiveVM.formatTime(data.time),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
