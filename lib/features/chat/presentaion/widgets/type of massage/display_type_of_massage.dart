import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';


import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utilties/helpers/message_type_enum.dart';
import '../../provider/massage/viewmodel/information/chat_list_user_viewmodel_provider.dart';
import '../full screan/full_screan_image_screan_widget.dart';
import '../video player/video_player.dart';

class DisplayTypeofMassage extends ConsumerStatefulWidget {
  final String message;
  final EnumData type;
  final double? maxWidth;
  final bool isReply;
  final String chatId;
  final Color? color;

  const DisplayTypeofMassage({
    Key? key,
    required this.message,
    required this.type,
    this.maxWidth,
    this.isReply = false,
    required this.chatId,
    required this.color
  }) : super(key: key);

  @override
  ConsumerState<DisplayTypeofMassage> createState() => _DisplayTypeofMassageState();
}

class _DisplayTypeofMassageState extends ConsumerState<DisplayTypeofMassage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool isPlaying = false;

  @override
  void initState() {
    super.initState();

    _audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) {
        setState(() {
          isPlaying = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = widget.maxWidth ?? (widget.isReply ? MediaQuery.of(context).size.width * 0.5 : MediaQuery.of(context).size.width * 0.65);

    switch (widget.type) {
      case EnumData.text:
      case EnumData.link:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
          ),
          constraints: BoxConstraints(maxWidth: width),
          child: _buildRichText(widget.message, widget.color ?? Colors.white),
        );

      case EnumData.image:
      case EnumData.gif:
    if (widget.chatId == null) {
    return const SizedBox();
    }

    final allMedia = ref.watch(
        chatListViewModelProvider(widget.chatId).select((state) => state.allMedia)
    );

    final currentIndex = ref.watch(
        chatListViewModelProvider(widget.chatId)
            .select((state) => state.allMedia.indexOf(widget.message))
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
            child: widget.message.isNotEmpty
                ? CachedNetworkImage(
              imageUrl: widget.message,
              fit: BoxFit.cover,
              width: widget.maxWidth ?? (widget.isReply ? MediaQuery.of(context).size.width * 0.5 : MediaQuery.of(context).size.width * 0.50),
              height: widget.isReply ? 100 : 200,
              placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
              errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 50),
            )
                : const SizedBox(),
          ),
        );

      case EnumData.video:
        return GestureDetector(
          onTap: () {

          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: widget.isReply ? MediaQuery.of(context).size.width * 0.5 :
              MediaQuery.of(context).size.width * 0.55,
              height: widget.isReply ? 100 : 200,
              child: CustomVideoPlayer(
                videoUrl: widget.message,
              ),
            ),
          ),
        );

      case EnumData.audio:
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: widget.isReply ? MediaQuery.of(context).size.width * 0.5 : MediaQuery.of(context).size.width * 0.55,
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
                  onPressed: () async {
                    if (isPlaying) {
                      await _audioPlayer.stop();
                      setState(() => isPlaying = false);
                    } else {
                      try {
                        final source = widget.message.startsWith('http')
                            ? UrlSource(widget.message)
                            : DeviceFileSource(widget.message);

                        await _audioPlayer.play(source);

                        setState(() => isPlaying = true);


                        _audioPlayer.onPlayerComplete.listen((event) {
                          if (mounted) setState(() => isPlaying = false);
                        });
                      } catch (e) {
                        print("Error playing audio: $e");
                        if (mounted) setState(() => isPlaying = false);
                      }
                    }
                  },
                ),
              ),
            ),
          ),
        );

      default:
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
          child: Text(widget.message, style: const TextStyle(color: Colors.black87, fontSize: 15)),
        );
    }
  }

  RichText _buildRichText(String text,Color color) {
    final linkRegex = RegExp(
      r'((https?:\/\/)?([a-zA-Z0-9-]+\.)+[a-zA-Z]{2,}(\/\S*)?)',
      caseSensitive: false,
    );

    List<InlineSpan> children = [];
    int start = 0;

    for (final match in linkRegex.allMatches(text)) {
      if (match.start > start) {
        children.add(
          TextSpan(
            text: text.substring(start, match.start),
            style: TextStyle(color:color, fontSize: 15),
          ),
        );
      }

      final url = text.substring(match.start, match.end);
      children.add(
        TextSpan(
          text: url,
          style: const TextStyle(
            color: Colors.blue,
            decoration: TextDecoration.underline,
            fontSize: 15,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () async {
              final uri = Uri.parse(url.startsWith('http') ? url : 'https://$url');
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
        ),
      );

      start = match.end;
    }

    if (start < text.length) {
      children.add(
        TextSpan(
          text: text.substring(start),
          style:  TextStyle(color: color, fontSize: 15),
        ),
      );
    }
//AppColors.kContentColorDarkTheme
    return RichText(
      text: TextSpan(children: children),
    );
  }
}
