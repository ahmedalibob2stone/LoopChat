import 'package:flutter/material.dart';

import 'add_members_sheet_widget.dart';

class GroupMembersHeaderSection extends StatelessWidget {
  final int membersCount;
  final bool canAdd;
  final bool isOwner;
  final bool isAdmin;
  final double titleFontSize;
  final  double  padding;
  final  double  avatarRadius;
  final double  iconSize;
  final String groupId;

  const GroupMembersHeaderSection({
    super.key,
 required this.membersCount, required this.canAdd,
    required this.isOwner, required this.isAdmin,
    required this.titleFontSize, required this.padding,
    required this.avatarRadius, required this.iconSize,
    required this.groupId
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Material(
        borderRadius: BorderRadius.circular(12),
        elevation: 2,
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Group Members',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$membersCount ${membersCount == 1 ? "member" : "members"}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

              if (canAdd)
                IconButton(
                  tooltip: 'Add members',
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => AddMembersSheet(titleFontSize: titleFontSize,
                      padding: padding, avatarRadius: avatarRadius, iconSize: iconSize, groupId:groupId),
                  ),
                  icon: const Icon(Icons.group_add),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
