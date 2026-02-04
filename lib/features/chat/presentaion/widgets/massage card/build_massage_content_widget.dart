
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


import '../../../../../../../core/constants/app_colors.dart';

import '../../../core/utilties/helpers/message_type_enum.dart';
import '../../provider/massage/viewmodel/information/chat_list_user_viewmodel_provider.dart';
import '../../state/massage/model/temp/temp_message_wrapper_entity.dart';
import '../full screan/full_screan_image_screan_widget.dart';
import '../type of massage/display_type_of_massage.dart';
import '../video player/video_player.dart';
import 'build_actual_content_widget.dart';
import 'build_replay_content_widget.dart';
import 'build_rich_text_widget.dart';


class BuildMassageContentWidget extends ConsumerWidget {
  final String message;
  final EnumData type;
  final String chatId;
  final bool isTempMessage;
  final TempMessageWrapper? tempMessage;

  const BuildMassageContentWidget({
    Key? key,
    required this.message,
    required this.type,
   required this.chatId,
    this.isTempMessage = false,
    this.tempMessage,
  }) : super(key: key);
  @override
  Widget build(BuildContext context,WidgetRef ref) {
    //  final width = MediaQuery.of(context).size.width;
    //  double replyMaxWidth = width * 0.5;
    if (isTempMessage && tempMessage != null) {
      final temp = tempMessage!.temp;

      if (type == EnumData.replaymassage) {
        return ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.66),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (temp.repliedText != null && temp.repliedText!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  margin: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: BuildReplayContentWidget(
                    text: temp.repliedText!,
                    type:  temp.repliedMessageType!,),
                ),
              BuildActualContentWidget(temp: temp,),
            ],
          ),
        );
      }

      switch (type) {
        case EnumData.text:
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color:  AppColors.messageCard,
              borderRadius: BorderRadius.circular(16),
            ),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.65,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BuildRichTextWidget( text: message,),
              ],
            ),
          );

        case EnumData.image:
          final imageFile = temp.file;
          final uploadedUrl = temp.uploadedUrl;


          final allMedia = ref.watch(
              chatListViewModelProvider(chatId).select((state) => state.allMedia)
          );

          final currentIndex = ref.watch(
              chatListViewModelProvider(chatId)
                  .select((state) => state.allMedia.indexOf(message))
          );
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FullscreenImageGallery(
                    media: allMedia,
                    initialIndex: currentIndex,
                  ),
                ),
              );
            },
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.55,
                    height: 200,
                    child: uploadedUrl != null
                        ? Image.network(uploadedUrl, fit: BoxFit.cover)
                        : (imageFile != null ? Image.file(imageFile, fit: BoxFit.cover) : const SizedBox()),
                  ),
                ),
                if (temp.showProgress)
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.0,
                        value: temp.progressValue,
                        color: Colors.blue,
                      ),
                    ),
                  ),
              ],
            ),
          );

        case EnumData.video:
          final String? videoUrl = temp?.file?.path?.endsWith('.mp4') == true
              ? temp!.file!.path
              : (message.endsWith('.mp4') ? message : null);

          if (videoUrl == null) {
            return Container(
              width: MediaQuery.of(context).size.width * 0.55,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
              ),
            );
          }
          final allMedia = ref.watch(
              chatListViewModelProvider(chatId).select((state) => state.allMedia)
          );

          final currentIndex = ref.watch(
              chatListViewModelProvider(chatId)
                  .select((state) => state.allMedia.indexOf(message))
          );


          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FullscreenImageGallery(
                    media: allMedia,
                    initialIndex: currentIndex,
                  ),
                ),
              );
            },
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.55,
                    height: 200,
                    child: CustomVideoPlayer(videoUrl: videoUrl),
                  ),
                ),
                if (temp?.showProgress ?? false)
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.0,
                        value: temp!.progressValue,
                        color: Colors.blue,
                      ),
                    ),
                  ),
              ],
            ),
          );

        case EnumData.audio:
          bool isPlaying = false;
          final audioUrl = isTempMessage ? temp!.file?.path ?? "" : message;
          final showProgress = isTempMessage ? temp!.showProgress : false;
          final progressValue = isTempMessage ? temp!.progressValue : 0.0;

          return Stack(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.55,
                  maxHeight: 65,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    color: Colors.black12,
                    child: Center(
                      child: IconButton(
                        iconSize: 36,
                        icon: Icon(
                          isPlaying ? Icons.pause_circle : Icons.play_circle,
                          color: Colors.grey.shade700,
                        ),
                        onPressed: () async {},
                      ),
                    ),
                  ),
                ),
              ),
              if (showProgress)
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.0,
                      value: progressValue,
                      color: Colors.blue,
                    ),
                  ),
                ),
            ],
          );

        case EnumData.gif:
          final gifUrl = temp.uploadedUrl;
          final gifFile = temp.file;
          final allMedia = ref.watch(
              chatListViewModelProvider(chatId).select((state) => state.allMedia)
          );

          final currentIndex = ref.watch(
              chatListViewModelProvider(chatId)
                  .select((state) => state.allMedia.indexOf(message))
          );


          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FullscreenImageGallery(
                    media: allMedia,
                    initialIndex: currentIndex,
                  ),
                ),
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.55,
                height: 200,
                child: gifUrl != null
                    ? Image.network(gifUrl, fit: BoxFit.cover)
                    : (gifFile != null ? Image.file(gifFile, fit: BoxFit.cover) : const SizedBox()),
              ),
            ),
          );

        case EnumData.link:
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color:  AppColors.messageCard,
              borderRadius: BorderRadius.circular(16),
            ),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.65,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BuildRichTextWidget( text:temp.link ?? message ?? "جاري رفع الرابط...",)
              ],
            ),
          );

        default:
          return DisplayTypeofMassage(message: message, type: type,chatId:chatId, color:Colors.white,);
      }
    } else {
      return DisplayTypeofMassage(message: message, type: type,chatId:chatId, color:Colors.white,);
    }  }
}

