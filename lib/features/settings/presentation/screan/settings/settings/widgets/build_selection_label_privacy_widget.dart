import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/constants/app_colors.dart';
import '../../../../../../../core/routes/page_routes.dart';

class BuildSelectionLabelPrivacyWidget extends StatelessWidget {
  final String title;
  final IconData icon;
  const BuildSelectionLabelPrivacyWidget({super.key
  ,required this.icon,
  required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.kkPrimaryColor),
      title: Text(title, style: const TextStyle(fontSize: 16)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color:AppColors.kkPrimaryColor),
      onTap: () {
        Navigator.of(context).pushNamed(PageRouter.PrivacyScreen);

      },
    );
  }
}
