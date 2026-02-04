import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/group/presentation/viewmodel/info/group_info_vm_permissions.dart';

import '../../../../../core/widgets/error/error_widget.dart';
import '../../../../../core/widgets/loading/loading_widget.dart';
import '../widgets/manage/animated+action_buttom.dart';
import 'package:loopchat/core/utilities/snackbar/app_snackbar.dart';
import '../../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../provider/viewmodel/info/group_info_viewmodel_provider.dart';
import '../../provider/viewmodel/mange/manage_members_viewmodel_provider.dart';
import '../../state/manage/manage_members_state.dart';

import '../widgets/manage/group_header_selection_widget.dart';
import '../widgets/manage/group_members_header_section_widget.dart';

class GroupProfile extends ConsumerStatefulWidget {
  final String groupId;
  final List<String>? members;

  const GroupProfile({
    Key? key,
    required this.groupId,
    required this.members,
  }) : super(key: key);

  @override
  ConsumerState<GroupProfile> createState() => _GroupProfileState();
}

class _GroupProfileState extends ConsumerState<GroupProfile> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(groupInfoViewModelProvider.notifier).listenToGroup(widget.groupId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double titleFontSize = screenWidth * 0.045;
    final double iconSize = screenWidth * 0.07;
    final double avatarRadiusContact = screenWidth * 0.07;
    final double padding = screenWidth * 0.02;

    ref.listen<MangeMembersState>(MangeMembersViewModelProvider, (previous, next) {
      if (next.errorMessage != null && next.errorMessage!.isNotEmpty) {
        AppSnackbar.showError(context, next.errorMessage!);
      } else if (next.successMessage != null &&
          next.successMessage!.isNotEmpty) {
        AppSnackbar.showSuccess(context, next.successMessage!);
      }
    });

    final groupInfoState = ref.watch(groupInfoViewModelProvider);
    final groupVM = ref.read(groupInfoViewModelProvider.notifier);
    final vm = ref.read(MangeMembersViewModelProvider.notifier);

    if (groupInfoState.isLoading) return const Loading();
    if (groupInfoState.error != null) {
      return ErrorScreanWidget(error: groupInfoState.error!);
    }
    if (groupInfoState.groupData == null) {
      return const ErrorScreanWidget(
        error: "Group data not found. Please check the group ID.",
      );
    }

    final group = groupInfoState.groupData!;
    final membersDisplayList = groupInfoState.members ?? [];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: const BackButton(),
        title: const SizedBox.shrink(),
      ),

      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: GroupHeaderSection(
              group: group,
              canEditName: groupVM.canEditName,
              canEditProfile: groupVM.canEditProfile,
              avatarRadius: 70.0,
            ),
          ),

          SliverToBoxAdapter(
            child: GroupMembersHeaderSection(
              membersCount: membersDisplayList.length,
              canAdd: groupVM.canAddMembers,
              isOwner: groupVM.Owner,
              isAdmin: groupVM.isAdmin,
              titleFontSize: titleFontSize,
              padding: padding,
              avatarRadius: avatarRadiusContact,
              iconSize: iconSize,
              groupId: widget.groupId,
            ),
          ),

          SliverList(
            delegate: SliverChildBuilderDelegate(
                  (context, index) {
                final memberData = membersDisplayList[index];

                return ref
                    .watch(userByIdStreamProvider(memberData.uid))
                    .when(
                  loading: () =>
                  const ListTile(title: Text("...")),
                  error: (e, _) =>
                      ListTile(title: Text("Error: $e")),
                  data: (user) {
                    return ListTile(
                      leading:
                        CircleAvatar(
                          backgroundColor: const Color(0xFFE0E0E0),
                          backgroundImage:user.profile.isNotEmpty
                              ? CachedNetworkImageProvider(user.profile)
                              : null,
                          child: user.profile.isEmpty
                              ? const Icon(Icons.person, size: 50, color: Colors.white)
                              : null,
                        ),
                      title: Text(user.name),
                      subtitle: Text(user.phoneNumber),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (memberData.isOwner)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade600,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'owner',
                                style: TextStyle(color: Colors.white),
                              ),
                            )
                          else if (memberData.isAdmin)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green.shade600,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'admin',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          const SizedBox(width: 10),
                          if ((groupVM.mangers) &&
                              !memberData.isOwner)
                            PopupMenuButton<String>(
                              onSelected: (action) async {
                                await vm.onMemberActionSelected(
                                  action: action,
                                  groupId: widget.groupId,
                                  userId: user.uid,
                                );
                              },
                              itemBuilder: (context) {
                                final actions =
                                <PopupMenuEntry<String>>[];

                                if (groupVM
                                    .canMakeAdmin(memberData)) {
                                  actions.add(
                                    const PopupMenuItem(
                                      value: 'addAdmin',
                                      child: Text('Make Admin'),
                                    ),
                                  );
                                }

                                if (groupVM
                                    .canRemoveAdmin(memberData)) {
                                  actions.add(
                                    const PopupMenuItem(
                                      value: 'removeAdmin',
                                      child: Text('Remove Admin'),
                                    ),
                                  );
                                }

                                if (groupVM
                                    .canRemoveMember(memberData)) {
                                  actions.add(
                                    const PopupMenuItem(
                                      value: 'removeMember',
                                      child: Text('Remove Member'),
                                    ),
                                  );
                                }

                                return actions;
                              },
                            ),
                        ],
                      ),
                    );
                  },
                );
              },
              childCount: membersDisplayList.length,
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (groupVM.canDeleteGroup)
                    AnimatedActionButton(
                      label: "Delete Group",
                      icon: Icons.delete_forever,
                      gradientColors: [
                        Colors.redAccent.shade700,
                        Colors.red.shade500
                      ],
                      shadowColor: Colors.red.withOpacity(0.4),
                      onPressed: () async {
                        await ref
                            .read(MangeMembersViewModelProvider.notifier)
                            .handleGroupExitOrDelete(
                          groupId: widget.groupId,
                          isOwner: true,
                          isMember: false,
                        );
                      },
                    ),
                  if (groupVM.canLeaveGroup)
                    AnimatedActionButton(
                      label: "Leave Group",
                      icon: Icons.logout_rounded,
                      gradientColors: [
                        Colors.orange.shade500,
                        Colors.deepOrange.shade400
                      ],
                      shadowColor: Colors.orange.withOpacity(0.4),
                      onPressed: () async {
                        await ref
                            .read(MangeMembersViewModelProvider.notifier)
                            .handleGroupExitOrDelete(
                          groupId: widget.groupId,
                          isOwner: false,
                          isMember: true,
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
