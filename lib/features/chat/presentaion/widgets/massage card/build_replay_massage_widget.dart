
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../core/utilties/helpers/message_type_enum.dart';
import '../type of massage/display_type_of_massage.dart';



class BuildReplayMassageWidget extends StatelessWidget {
  final String repliedText;
  final String username;
  final EnumData repliedMessageType;
  final  double replyMaxWidth;
  final String chatId;


  const BuildReplayMassageWidget( {
    Key? key,
    required this.repliedText,
    required this.username,
    required this.repliedMessageType,
    required this.chatId,
  required this.replyMaxWidth,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {

    return Container(
      width: replyMaxWidth,
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade200.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: Colors.grey.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (username.isNotEmpty) ...[
            Text(
              username,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),

            ),


            const SizedBox(height: 4),
            Container(
              height: 1,
              width: double.infinity,
              color: Colors.black.withOpacity(0.2),
              margin: const EdgeInsets.only(bottom: 4),
            ),
          ],

      if (repliedMessageType == EnumData.text || repliedMessageType == EnumData.link)
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: replyMaxWidth - 16),
              child: DisplayTypeofMassage(
                message: repliedText,
                type: repliedMessageType,
                maxWidth: replyMaxWidth - 16, chatId:chatId, color:Colors.white,
              ),
            )
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: replyMaxWidth - 16,
                  maxHeight: 120,
                ),
                child: DisplayTypeofMassage(
                  message: repliedText,
                  type: repliedMessageType,chatId:chatId, color:Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

