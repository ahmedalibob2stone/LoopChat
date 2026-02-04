  import 'package:flutter/material.dart';
  import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/settings/presentation/screan/settings/settings/widgets/build_selection_label_account_widget.dart';
import 'package:loopchat/features/settings/presentation/screan/settings/settings/widgets/build_selection_label_privacy_widget.dart';
import 'package:loopchat/features/settings/presentation/screan/settings/settings/widgets/profile_header_widget.dart';

import '../../../../../../core/constants/app_colors.dart';

  class SettingsScreen extends ConsumerWidget {
    const SettingsScreen({Key? key}) : super(key: key);

    @override
    Widget build(BuildContext context,WidgetRef ref) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Settings', style: TextStyle(color: Colors.white)),
          elevation: 1,
          iconTheme: const IconThemeData(color: Colors.black),
          backgroundColor: AppColors.kkPrimaryColor,

          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: ListView(
          children: [
            const SizedBox(height: 16),
            ProfileHeaderWidget( ),
            const Divider(),
            BuildSelectionLabelAccountWidget( icon:  Icons.key, title:'Account'),
            BuildSelectionLabelPrivacyWidget( icon: Icons.lock, title:'Privacy',),
            _buildSettingTile(context, 'Security', Icons.security),
            _buildSettingTile(context, 'Two-step verification', Icons.verified_user),
            _buildSettingTile(context, 'Change number', Icons.swap_horiz),
            _buildSettingTile(context, 'Request account info', Icons.info_outline),
            const Divider(),
            _buildSettingTile(context, 'Avatar', Icons.emoji_emotions_outlined),
            _buildSettingTile(context, 'Chats', Icons.chat_bubble_outline),
            _buildSettingTile(context, 'Notifications', Icons.notifications_none),
            _buildSettingTile(context, 'Storage and data', Icons.sd_storage),
            const Divider(),
            _buildSettingTile(context, 'App language', Icons.language),
            _buildSettingTile(context, 'Help', Icons.help_outline),
            _buildSettingTile(context, 'Invite a friend', Icons.group_add_outlined),
          ],
        ),
      );
    }




    Widget _buildSettingTile(BuildContext context, String title, IconData icon) {
      return ListTile(
        leading: Icon(icon, color: AppColors.kkPrimaryColor),
        title: Text(title, style: const TextStyle(fontSize: 16)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color:AppColors.kkPrimaryColor),
        onTap: () {

        },
      );
    }



  }
