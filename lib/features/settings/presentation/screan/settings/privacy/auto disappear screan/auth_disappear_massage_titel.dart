import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'auto_disappear_sscrean.dart';

class AutoDisappearMessageTile extends StatelessWidget {
  final String rightSideText;
  final VoidCallback onTap;

  const AutoDisappearMessageTile({
    Key? key,
    required this.rightSideText,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AutoDisappearSettingsScreen(),
          ),
        );
      },
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const SizedBox(height: 4),
            Text(
              'Auto Disappear Messages Timer',
              style: TextStyle(
                fontSize: 16,
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Start new chats with self-disappearing messages. You can adjust the visibility duration using the timer.',
              style: TextStyle(
                fontSize: 10,
                color: Colors.black54,
              ),
            ),
          ],
        ),
        trailing: Text(
          rightSideText,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.blueAccent,
          ),
        ),
      ),
    );
  }
}
