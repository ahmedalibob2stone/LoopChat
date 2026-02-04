import 'package:flutter/scheduler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:extended_text_field/extended_text_field.dart';
import 'package:loopchat/core/utilities/snackbar/app_snackbar.dart';

import '../../../../../../../core/constants/app_colors.dart';
import '../../../../../../../core/utilities/picking/pick_gif.dart';
import '../../../../provider/massage/stream/massage_replay_provider.dart';
import '../../../../provider/massage/viewmodel/sending/file_massage_viewmodel_provider.dart';
import '../../../../provider/massage/viewmodel/sending/gift_massage_viewmodel_provider.dart';
import '../../../../provider/massage/viewmodel/sending/text_link_message_viewmodel_provider.dart';
import '../../../../state/massage/sending/chat_input_state.dart';
import '../../../../widgets/link/link_text_span_builder.dart';
import '../../../../widgets/massage reply/message_reply_widget.dart';


class BottomFileForChat extends ConsumerStatefulWidget {
  final String chatId;
  final bool isGroupChat;
  final String username;
  const BottomFileForChat({
    required this.chatId,
    required this.isGroupChat,
    required this.username,
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<BottomFileForChat> createState() => _BottomFileForChatState();
}

class _BottomFileForChatState extends ConsumerState<BottomFileForChat> {
  final TextEditingController message = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(fileMessageViewModelProvider.notifier).initRecorder();


    });
  }

  @override
  void dispose() {
    message.dispose();
    super.dispose();

  }

  Future<void> closeRecorder() async {
    ref.read(fileMessageViewModelProvider.notifier).closeRecorder();
  }

  Future<void> sendMessage() async {
    if (!mounted) return;

    ref.read(textLinkMessageViewModelProvider.notifier).sendMessage(
      text: message.text.trim(),
      chatId: widget.chatId,
      isGroupChat: widget.isGroupChat,
      username: widget.username,
    );
    if (!mounted) return;
    message.clear();
  }
  final PickGifs pickGifs=PickGifs();

  Future<void> selectGIF() async {
    if (!mounted) return;

    final gif = await pickGifs.PickGif(context);
    if (!mounted) return;

    final gifUrl = gif?.images?.original?.url;
    if (gifUrl == null || gifUrl.isEmpty) return;
    final chatVM = ref.read(gifMessageViewModelProvider.notifier);
    await chatVM.sendGif(
      chatId: widget.chatId,
      isGroupChat: widget.isGroupChat,
      username: widget.username, gifUrl:gifUrl,
    );
  }

  Future<void> selectImage() async {
    ref.read(fileMessageViewModelProvider.notifier)
        .SelectImage(widget.chatId, widget.isGroupChat, widget.username);
  }

  Future<void> selectVideo() async {
    ref.read(fileMessageViewModelProvider.notifier)
        .SelectVideo(widget.chatId, widget.isGroupChat, widget.username);
  }

  Future<void> selectMedia(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.image, color: Colors.blue),
                title: const Text("Photo"),
                onTap: () async {
                  Navigator.pop(context);
                  selectImage();
                  _clearReply(ref);
                },
              ),
              ListTile(
                leading: const Icon(Icons.videocam, color: Colors.green),
                title: const Text("Video"),
                onTap: () async {
                  Navigator.pop(context);
                  selectVideo();
                  _clearReply(ref);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void toggleEmojiKeyboard() {
    ref.read(fileMessageViewModelProvider.notifier).toggleEmoji();
  }

  void handleAudioRecording() async {
    if (!mounted) return;
    ref.read(fileMessageViewModelProvider.notifier)
        .handleRecording(widget.chatId, widget.isGroupChat, widget.username);
  }

  void _clearReply(WidgetRef ref) {
    ref.read(messageReplyProvider.notifier).state = null;
  }

  @override
  Widget build(BuildContext context) {
    final FocusNode focusNode = ref.read(fileMessageViewModelProvider.notifier).focusNode;

    return Column(
      children: [
        Consumer(
          builder: (context, ref, _) {
            final messageReply = ref.watch(messageReplyProvider);
            if (messageReply != null) {
              return Message_Reply(chatId: widget.chatId, color: null,);
            } else {
              return const SizedBox.shrink();
            }
          },
        ),
        Row(
          children: <Widget>[
            Expanded(
              child: Consumer(
                builder: (context, ref, _) {
                  ref.listen<ChatInputState>(fileMessageViewModelProvider, (previous, next) {
                    if (!mounted) return;
                    if (next.error != null && next.error!.isNotEmpty) {
                      SchedulerBinding.instance.addPostFrameCallback((_) {
                        if (!mounted) return;

                        AppSnackbar.showError(context, next.error!);
                      });
                    }
                    if (next.blockMassage != null && next.blockMassage!.isNotEmpty) {
                      SchedulerBinding.instance.addPostFrameCallback((_) {
                        if (!mounted) return;

                        AppSnackbar.showError(context, next.blockMassage!);
                      });
                    }
                  });

                  final gifVMState = ref.watch(gifMessageViewModelProvider);
                  final textVM = ref.read(textLinkMessageViewModelProvider.notifier);

                  return Column(
                    children: [
                      ExtendedTextField(
                        focusNode: focusNode,
                        controller: message,
                        maxLines: 4,
                        minLines: 1,
                        specialTextSpanBuilder: LinkTextSpanBuilder(),
                        autocorrect: true,
                        onChanged: (val) {
                          textVM.updateMessageText(val);
                        },
                        decoration: InputDecoration(
                          hintText: "Message...",
                          hintStyle: const TextStyle(color: Colors.black54),
                          filled: true,
                          fillColor: Colors.grey[200],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30.0),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: toggleEmojiKeyboard,
                                icon: const Icon(
                                  Icons.emoji_emotions,
                                  color: AppColors.kkPrimaryColor,
                                  size: 20,
                                ),
                              ),
                              IconButton(
                                onPressed: () => selectGIF(),
                                icon: const Icon(
                                  Icons.gif_outlined,
                                  color: AppColors.kkPrimaryColor,
                                  size: 30,
                                ),
                              ),
                            ],
                          ),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => selectMedia(context),
                                icon: const Icon(
                                  Icons.attach_file,
                                  color: AppColors.kkPrimaryColor,
                                  size: 20,
                                ),
                              ),
                              IconButton(
                                onPressed: selectImage,
                                icon: const Icon(
                                  Icons.camera_alt,
                                  color: AppColors.kkPrimaryColor,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (gifVMState.isShowEmoji)
                        SizedBox(
                          height: 310,
                          child: EmojiPicker(
                            onEmojiSelected: (category, emoji) {
                              message.text += emoji.emoji;
                              message.selection = TextSelection.fromPosition(
                                  TextPosition(offset: message.text.length));
                              textVM.updateMessageText(message.text);
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(width: 5),
            Consumer(
              builder: (context, ref, _) {
                ref.listen<ChatInputState>(textLinkMessageViewModelProvider, (previous, next) {
                  if (!mounted) return;
                  if (next.error != null && next.error!.isNotEmpty) {
                    SchedulerBinding.instance.addPostFrameCallback((_) {
                      AppSnackbar.showError(context, next.error!);
                    });
                  }
                  if (next.blockMassage != null && next.blockMassage!.isNotEmpty) {
                    SchedulerBinding.instance.addPostFrameCallback((_) {
                      AppSnackbar.showError(context, next.blockMassage!);
                    });
                  }
                });
                final textState = ref.watch(textLinkMessageViewModelProvider);
                final fileState = ref.watch(fileMessageViewModelProvider);
                return FloatingActionButton(
                  onPressed: () {
                    if (textState.isShowSendMessage) {
                      sendMessage();
                      _clearReply(ref);
                    } else {
                      handleAudioRecording();
                    }
                  },
                  backgroundColor: AppColors.kkPrimaryColor,
                  child: Icon(
                    textState.isShowSendMessage
                        ? Icons.send
                        : fileState.isRecording
                        ? Icons.stop
                        : Icons.mic,
                    color: Colors.white,
                    size: 24,
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}
