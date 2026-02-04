import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';

class ArchiveTitelWidget extends StatelessWidget {
  final bool isSelectionMode;
  final int selectedCount;
  final VoidCallback onClearSelection;
  final VoidCallback onArchive;
  final VoidCallback onDelete;
  final VoidCallback onOpenArchiveScreen;
  const ArchiveTitelWidget( {
    Key? key,

    required this.isSelectionMode,
    required this.selectedCount,
    required this.onClearSelection,
    required this.onArchive,
    required this.onDelete,
    required this.onOpenArchiveScreen,

  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!isSelectionMode) {
      return ListTile(
        leading: const Icon(Icons.archive, size: 20, color: AppColors.kkPrimaryColor),
        title: const Text("Archive",style: const TextStyle(

          fontWeight: FontWeight.bold,
        ),),
        onTap: onOpenArchiveScreen,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: onClearSelection,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),

          const SizedBox(width: 8),

          /// 🔥 النص يأخذ كل المساحة المتبقية
          Expanded(
            child: Text(
              "$selectedCount Selected",
              maxLines: 1,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          /// 🔥 الأيقونات بدون مسافات ضخمة
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.volume_mute, color: AppColors.kkPrimaryColor),
                onPressed: () {},
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              IconButton(
                icon: const Icon(Icons.push_pin, color: AppColors.kkPrimaryColor),
                onPressed: () {},
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              IconButton(
                icon: const Icon(Icons.archive,color: AppColors.kkPrimaryColor),
                onPressed: onArchive,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: onDelete,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
