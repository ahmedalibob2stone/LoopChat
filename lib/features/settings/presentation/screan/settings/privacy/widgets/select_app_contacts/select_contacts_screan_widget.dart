import 'package:flutter/material.dart';

import '../../../../../../../../core/constants/app_colors.dart';
import '../../../../../../../user/domain/entities/user_entity.dart';


class SelectContactsScreen extends StatefulWidget {
  final List<UserEntity> appContacts;
  final List<UserEntity> nonAppContacts;
  final List<String> initiallySelected;
  final void Function(List<String>)? onSave;

  const SelectContactsScreen({
    super.key,
    required this.appContacts,
    required this.nonAppContacts,
    this.initiallySelected = const [],
    this.onSave,
  });

  @override
  State<SelectContactsScreen> createState() => _SelectContactsScreenState();
}


class _SelectContactsScreenState extends State<SelectContactsScreen> {
  late Set<String> selectedUids;

  @override
  void initState() {
    super.initState();
    selectedUids = widget.initiallySelected.toSet();
  }

  void toggleSelection(String uid) {
    setState(() {
      if (selectedUids.contains(uid)) {
        selectedUids.remove(uid);
      } else {
        selectedUids.add(uid);
      }
    });
  }

  void submitSelection() {
    Navigator.pop(context, selectedUids.toList());
    setState(() {
      selectedUids.clear();
    });
  }

  void saveSelection() {
    if (widget.onSave != null) {
      widget.onSave!(selectedUids.toList());
    }

    setState(() {
      selectedUids.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(' successfully selected'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Widget buildUserTile(UserEntity user) {
    final isSelected = selectedUids.contains(user.uid);

    return InkWell(
      onTap: () => toggleSelection(user.uid),
      child: Card(
        elevation: 2,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage:
                user.profile.isNotEmpty ? NetworkImage(user.profile) : null,
                child: user.profile.isEmpty
                    ? const Icon(Icons.person, size: 28)
                    : null,
              ),
              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.phoneNumber ?? '',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),

              Icon(
                isSelected
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: isSelected ? AppColors.kkPrimaryColor : Colors.grey,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Contacts to Exclude',style:TextStyle(fontSize: 16,fontWeight: FontWeight.bold),),
        actions: [
          TextButton(
            onPressed: submitSelection,
            child: const Text('Done', style: TextStyle(color: Colors.white,)),
          ),
        ],
      ),
      body: ListView(
        children: [
          if (widget.appContacts.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Contacts on App',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            ...widget.appContacts.map(buildUserTile).toList(),
          ],

          if (widget.nonAppContacts.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Invite Contacts',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            ...widget.nonAppContacts.map(buildUserTile).toList(),
          ],
        ],
      ),

      floatingActionButton: selectedUids.isNotEmpty
          ? FloatingActionButton(
        backgroundColor: AppColors.kkPrimaryColor,
        onPressed: saveSelection,
        child: const Icon(
          Icons.check,
          size: 30,
          color: Colors.white,
        ),
      )
          : null,
    );
  }
}