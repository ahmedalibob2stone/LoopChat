
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/constants/app_colors.dart';
import '../../../../../../../core/routes/page_routes.dart';

class BuildSelectionLabelAccountWidget extends StatelessWidget {
 final String title;
     final IconData icon;
  const BuildSelectionLabelAccountWidget( {super.key
    ,required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pushNamed(PageRouter.AccountDetailsScreen);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.kkPrimaryColor,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,

                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Security notifications, change number',
                  style: TextStyle(
                    fontSize: 12,

                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
