import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:loopchat/core/constants/app_colors.dart';
import 'package:swipe_to/swipe_to.dart';
import '../../../core/utilties/helpers/message_type_enum.dart';
import '../type of massage/display_type_of_massage.dart';


class SenderMessageCard extends StatelessWidget {
  final String message;
  final String date;
  final EnumData type;
  final VoidCallback onRightSwipe;
  final String repliedText;
  final String username;
  final EnumData repliedMessageType;
  final String profileUrl;
  final bool isGroupChat;
  final String chatId;
  const SenderMessageCard({
    Key? key,
    required this.message,
    required this.date,
    required this.type,
    required this.onRightSwipe,
    required this.repliedText,
    required this.username,
    required this.repliedMessageType,
    required this.profileUrl,
    required this.isGroupChat,
    required this.chatId
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isReplying = repliedText.isNotEmpty;
    if (isGroupChat) {
      return SwipeTo(
        onRightSwipe: (_) => onRightSwipe(),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: CachedNetworkImageProvider(profileUrl),
              ),
              Align(

                child: IntrinsicWidth(
                  child: Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    color: Colors.white,
                    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    child: Stack(
                      children: [
                        Padding(
                          padding: type == EnumData.text
                              ? const EdgeInsets.fromLTRB(10, 5, 10, 20)
                              : type == EnumData.replaymassage
                              ? const EdgeInsets.fromLTRB(20, 5, 25, 25)
                              : const EdgeInsets.fromLTRB(5, 5, 5, 25),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // الرد على الرسائل
                              if (isReplying)
                                Container(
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
                                            color: Colors.black87,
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
                                      ConstrainedBox(
                                        constraints: repliedMessageType == EnumData.audio
                                            ? BoxConstraints(maxWidth: width * 0.55, maxHeight: 65)
                                            : BoxConstraints(maxWidth: width * 0.55),
                                        child: DisplayTypeofMassage(
                                          message: repliedText,
                                          type: repliedMessageType,
                                          maxWidth: repliedMessageType == EnumData.audio ? width * 0.55 : null,
                                          chatId:chatId,  color:AppColors.kContentColorDarkTheme,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (isReplying) const SizedBox(height: 6),

                              // الرسالة الأصلية
                              ConstrainedBox(
                                constraints: type == EnumData.audio
                                    ? BoxConstraints(maxWidth: width * 0.65, maxHeight: 65)
                                    : BoxConstraints(maxWidth: width * 0.65),
                                child: DisplayTypeofMassage(
                                  message: message,
                                  type: type,
                                  maxWidth: type == EnumData.audio ? width * 0.65 : null,
                                  chatId:chatId,  color:AppColors.kContentColorDarkTheme,

                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          bottom: 8,
                          left: 15,
                          child: Text(
                            date,
                            style: const TextStyle(fontSize: 10, color: AppColors.kkPrimaryColor,),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else{
      return SwipeTo(
      onRightSwipe: (_) => onRightSwipe(),
      child: Align(
        alignment: Alignment.centerLeft,
        child: IntrinsicWidth(
          child: Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            color: Colors.white,
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Stack(
              children: [
                Padding(
                  padding: type == EnumData.text
                      ? const EdgeInsets.fromLTRB(10, 5, 10, 20)
                      : type == EnumData.replaymassage
                      ? const EdgeInsets.fromLTRB(20, 5, 25, 25)
                      : const EdgeInsets.fromLTRB(5, 5, 5, 25),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isReplying)
                        Container(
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
                                    color: Colors.black87,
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
                              ConstrainedBox(
                                constraints: repliedMessageType == EnumData.audio
                                    ? BoxConstraints(maxWidth: width * 0.55, maxHeight: 65)
                                    : BoxConstraints(maxWidth: width * 0.55),
                                child: DisplayTypeofMassage(
                                  message: repliedText,
                                  type: repliedMessageType,
                                  maxWidth: repliedMessageType == EnumData.audio ? width * 0.55 : null,
                                  chatId:chatId, color:AppColors.kContentColorDarkTheme,

                                ),
                              ),
                            ],
                          ),
                        ),
                      if (isReplying) const SizedBox(height: 6),

                      // الرسالة الأصلية
                      ConstrainedBox(
                        constraints: type == EnumData.audio
                            ? BoxConstraints(maxWidth: width * 0.65, maxHeight: 65)
                            : BoxConstraints(maxWidth: width * 0.65),
                        child: DisplayTypeofMassage(
                          message: message,
                          type: type,
                          maxWidth: type == EnumData.audio ? width * 0.65 : null,
                          chatId:chatId, color:AppColors.kContentColorDarkTheme,

                        ),
                      ),
                    ],
                  ),
                ),

                Positioned(
                  bottom: 8,
                  left: 15,
                  child: Text(
                    date,
                    style: const TextStyle(fontSize: 10, color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );}

  }
}

