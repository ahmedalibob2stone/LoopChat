import 'package:flutter/material.dart';
import '../../../../../../core/constants/app_colors.dart';
import '../../../../../../core/routes/page_routes.dart';
import 'account manage/add_account_bottom_sheet.dart';

class AccountDetailsScreen extends StatelessWidget {
  const AccountDetailsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account',style: TextStyle(color: Colors.white),),
        backgroundColor: AppColors.kkPrimaryColor,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.verified_user),
            title: const Text('Security notifications'),
            onTap: () =>
                Navigator.of(context).pushNamed(PageRouter.SecurityNotificationsScreen)
            ,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text('Email address'),
            onTap: () async {
              final updatedEmail =
              Navigator.of(context).pushNamed(PageRouter.EditEmailScreen);

              if (updatedEmail != null) {
                print('تم حفظ البريد الإلكتروني: $updatedEmail');
              }
            },

          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text('Two-step verification'),
            onTap: () =>
                Navigator.of(context).pushNamed(PageRouter.TwoStepVerificationScreen)
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.phone_android),
            title: const Text('Change number'),
            onTap: () =>     Navigator.of(context).pushNamed(PageRouter.ChangeNumberInfoScreen)
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.file_copy),
            title: const Text('Request account info'),
            onTap: () =>    Navigator.of(context).pushNamed(PageRouter.AccountReportScreen)
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.person_add),
            title: const Text('Add account'),
            onTap: () {
              showModalBottomSheet(
                context: context,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                isScrollControlled: true,
                builder: (context) => const AddAccountBottomSheet(),
              );
            },

          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Delete account', style: TextStyle(color: Colors.red)),
            onTap: () =>     Navigator.of(context).pushNamed(PageRouter.DeleteAccountScreen)

          ),
        ],
      ),
    );
  }
}
