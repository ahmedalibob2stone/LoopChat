import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../core/constants/app_colors.dart';
import '../../../../domain/entities/group_entity.dart';
import '../../../provider/viewmodel/info/update_group_info_viewmodel_provider.dart';

class GroupHeaderSection extends ConsumerWidget {
  final GroupEntity group;
  final bool canEditName;
  final bool canEditProfile;
  final double avatarRadius;
  const GroupHeaderSection({
    super.key,
    required this.group,
    required this.canEditName,
    required this.canEditProfile,
    required this.avatarRadius,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final updateVM = ref.watch(updateGroupInfoViewModelProvider.notifier);
    final updateState = ref.watch(updateGroupInfoViewModelProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24.0),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              CircleAvatar(
                radius: avatarRadius,
                backgroundColor: Colors.grey.shade200,
                backgroundImage: updateVM.getSelectedImage(group.groupId) != null
                    ? FileImage(updateVM.getSelectedImage(group.groupId)!)
                    : (group.groupPic.isNotEmpty ? CachedNetworkImageProvider(group.groupPic) : null) as ImageProvider?,
                child: (updateVM.getSelectedImage(group.groupId) == null &&
                    group.groupPic.isEmpty &&
                    !updateState.isLoading)
                    ? const Icon(Icons.group, size: 60, color: Colors.grey)
                    : null,
              ),


              if (updateState.isLoading)
                Positioned.fill(
                  child:Container(
                    alignment: Alignment.center,
                    color: Colors.transparent,
                    child: const SizedBox(
                      height: 36,
                      width: 36,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    ),
                  ),
                ),

              if (canEditProfile)
                Positioned(
                  bottom: 0,
                  right:5,
                  child: GestureDetector(
                    onTap: () async {
                      await updateVM.pickAndUploadImage(groupId: group.groupId);
                    },
                    child: CircleAvatar(
                      radius: 17,
                      backgroundColor: AppColors.kkPrimaryColor,
                      child:  Icon(Icons.add_a_photo, color: Colors.white, size: 19),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 16),

          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    group.name,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  if (canEditName)
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: GestureDetector(
                        onTap: () {
                          showEditGroupDialog(group.groupId, group.name,ref,context);
                        },
                        child: Icon(
                          Icons.edit,
                          color: AppColors.kkPrimaryColor,
                          size: 22,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          )
        ],
      ),
    );  }
  void showEditGroupDialog(
      String groupId,
      String currentName,
      WidgetRef ref,
      BuildContext context,
      ) {
    final controller = TextEditingController(text: currentName);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final state = ref.watch(updateGroupInfoViewModelProvider);
            final vm =
            ref.read(updateGroupInfoViewModelProvider.notifier);

            return AlertDialog(
              title: const Text('Edit Group Name'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    decoration:
                    const InputDecoration(labelText: 'Group Name'),
                  ),
                  const SizedBox(height: 30),
                  if (state.isLoading)
                    const CircularProgressIndicator(),
                ],
              ),
              actions: [
                TextButton(
                  onPressed:
                  state.isLoading ? null : () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: state.isLoading
                      ? null
                      : () async {
                    await vm.updateGroupInfo(
                      groupId: groupId,
                      newName: controller.text.trim(),
                      isNameOnly: true,
                    );

                    if (context.mounted && !state.isLoading) {
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }


}



