
import 'package:flutter/material.dart';
import '../../../core/utilties/helpers/message_type_enum.dart';


class BuildReplayContentWidget extends StatelessWidget {
  final String text;
  final EnumData? type;
  const BuildReplayContentWidget( {
    Key? key,
    required this.text,
    required this.type,

  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case EnumData.text:
        return Text(
          text,
          style: const TextStyle(
              color: Colors.black87, fontStyle: FontStyle.italic, fontSize: 13),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        );
      case EnumData.image:
        return Row(
          children: const [
            Icon(Icons.image, size: 20),
            SizedBox(width: 4),
            Text("Photo", style: TextStyle(fontSize: 13))
          ],
        );
      case EnumData.video:
        return Row(
          children: const [
            Icon(Icons.videocam, size: 20),
            SizedBox(width: 4),
            Text("Video", style: TextStyle(fontSize: 13))
          ],
        );
      case EnumData.audio:
        return Row(
          children: const [
            Icon(Icons.audiotrack, size: 20),
            SizedBox(width: 4),
            Text("Audio", style: TextStyle(fontSize: 13))
          ],
        );
      case EnumData.gif:
        return Row(
          children: const [
            Icon(Icons.gif, size: 20),
            SizedBox(width: 4),
            Text("GIF", style: TextStyle(fontSize: 13))
          ],
        );
      case EnumData.link:
        return Row(
          children: const [
            Icon(Icons.link, size: 20),
            SizedBox(width: 4),
            Text("Link", style: TextStyle(fontSize: 13))
          ],
        );
      default:
        return const SizedBox();
    }
  }
}

