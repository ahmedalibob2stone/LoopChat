import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';


import '../../../core/utilties/helpers/message_type_enum.dart';
import '../../state/massage/model/temp/temp_massage_entity.dart';
import '../video player/video_player.dart';
import 'build_rich_text_widget.dart';

class BuildActualContentWidget extends StatelessWidget {

  final TempMessage temp;

  const BuildActualContentWidget( {
    Key? key,
  required this.temp,

  }) : super(key: key);

  @override
  Widget build(BuildContext context) {

    switch (temp.type) {
      case EnumData.text:
        return BuildRichTextWidget( text: temp.text,);
      case EnumData.image:
        final uploadedUrl = temp.uploadedUrl;
        final file = temp.file;
        return ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: uploadedUrl != null
              ? Image.network(uploadedUrl, fit: BoxFit.cover)
              : (file != null ? Image.file(file, fit: BoxFit.cover) : const SizedBox()),
        );
      case EnumData.video:
        final file = temp.file!;
        return CustomVideoPlayer(videoUrl: file.path);
      case EnumData.audio:
        bool isPlaying = false;
        return IconButton(
          icon: Icon(isPlaying ? Icons.pause_circle : Icons.play_circle),
          onPressed: () {},
        );
      case EnumData.gif:
        return temp.file != null
            ? Image.file(temp.file!, fit: BoxFit.cover)
            : const Icon(Icons.broken_image, size: 50, color: Colors.grey);
      case EnumData.link:
        return BuildRichTextWidget( text: temp.text,);
      case EnumData.replaymassage:
        return BuildRichTextWidget( text: temp.text,);
    }
  }
}
