  import 'dart:io';
  import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
  import 'package:flutter/material.dart';
  import 'package:flutter_riverpod/flutter_riverpod.dart';
  import 'package:loopchat/core/utilities/snackbar/app_snackbar.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../provider/viewmodel/upload/upload_status_viewmodel_provider.dart';
  import '../../state/upload/upload_status_state.dart';
  class UploadStatusScrean extends ConsumerStatefulWidget {
    final File file;
    const UploadStatusScrean({required this.file, Key? key}) : super(key: key);
    @override
    _UploadStatusScreanState createState() => _UploadStatusScreanState();
  }
  class _UploadStatusScreanState extends ConsumerState<UploadStatusScrean> {
    double _verticalDrag = 0;
    final TextEditingController messageController = TextEditingController();

    @override
    void dispose() {
      //ref.read(uploadStatusViewModelProvider.notifier).toggleEmoji();


      super.dispose();
    }

    void _toggleEmojiKeyboard() {
      ref.read(uploadStatusViewModelProvider.notifier).toggleEmoji();
    }

    void _addStatus() async {
      final text = ref.read(uploadStatusViewModelProvider.notifier).messageController.text.trim();


      await ref.read(uploadStatusViewModelProvider.notifier).uploadStatus(
        file: widget.file,
        seenBy: {},
        statusMessage: text,
      );
    }

    @override
    void initState() {
      super.initState();


    }

    @override
    Widget build(BuildContext context) {
      final state = ref.watch(uploadStatusViewModelProvider);
      final stateVm = ref.watch(uploadStatusViewModelProvider.notifier);

      final screenHeight = MediaQuery.of(context).size.height;
      final FocusNode focusNode = stateVm.focusNode;

      ref.listen<UploadStatusState>(
        uploadStatusViewModelProvider,
            (previous, next) {


          if (next.error != null) {
            if (!mounted) return;
            AppSnackbar.showError(context, next.error!);

          }

          if (next.success && next.message != null) {
            if (!mounted) return;

            AppSnackbar.showSuccess(context, next.message!);

            Future.delayed(const Duration(milliseconds: 300), () {
              if (mounted) Navigator.pop(context);
            });
          }
        },
      );

      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            GestureDetector(
              onVerticalDragUpdate: (details) {
                setState(() {
                  _verticalDrag += details.delta.dy;
                });
              },
              onVerticalDragEnd: (details) {
                if (_verticalDrag > screenHeight * 0.2) {
                  Navigator.pop(context);
                }
                setState(() => _verticalDrag = 0);
              },
              child: Transform.translate(
                offset: Offset(0, _verticalDrag),
                child: InteractiveViewer(
                  panEnabled: true,
                  scaleEnabled: true,
                  child: Image.file(
                    widget.file,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
              ),
            ),

            Positioned.fill(
              child: Container(color: Colors.black38),
            ),

            Align(
              alignment: Alignment.bottomCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            focusNode: focusNode,
                            controller: stateVm.messageController,
                            maxLines: 4,
                            minLines: 1,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: "Add a message...",
                              hintStyle: const TextStyle(color: Colors.white70),
                              filled: true,
                              fillColor: Colors.black38,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30.0),
                                borderSide: BorderSide.none,
                              ),
                              prefixIcon: IconButton(
                                onPressed: _toggleEmojiKeyboard,
                                icon: const Icon(Icons.emoji_emotions, color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FloatingActionButton(
                          backgroundColor: AppColors.kkPrimaryColor,
                          onPressed: _addStatus,
                          child: const Icon(Icons.send, size: 20,color:Colors.white),
                        ),
                      ],
                    ),
                  ),

                  if (state.isShowEmoji)
                    SizedBox(
                      height: 250,
                      child: EmojiPicker(

                        onEmojiSelected: (category, emoji) {
                          stateVm.textSelectionWithEmoji(emoji);

                        },
                        config: Config(
                          emojiViewConfig: EmojiViewConfig(emojiSizeMax: 32),
                        ),
                      ),
                    ),

                ],
              ),
            ),

            if (state.isLoading)
              const Center(
                child: CircularProgressIndicator(
                  color:AppColors.kkPrimaryColor,
                ),
              ),
          ],
        ),
      );
    }
  }
