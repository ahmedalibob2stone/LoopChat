import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/status/presentation/screan/story/widget/seen_user_sheet.dart';
import 'package:story_view/widgets/story_view.dart';

import 'package:loopchat/core/utilities/snackbar/app_snackbar.dart';
import '../../../domain/entities/status_entity.dart';
import '../../provider/viewmodel/story/story_status_viewmodel_provider.dart';
import '../../state/story/story_status_state.dart';


class StatusStoryScrean extends ConsumerStatefulWidget {
  final StatusEntity statusData;
  final bool isMyStatus;

  const StatusStoryScrean({
    Key? key,
    required this.statusData,
    required this.isMyStatus,
  }) : super(key: key);

  @override
  ConsumerState<StatusStoryScrean> createState() => _StatusStoryScreanState();
}

class _StatusStoryScreanState extends ConsumerState<StatusStoryScrean> {

  List<Widget> buildSeenUsersList(WidgetRef ref, List<String> seenUids) {
    final storyState = ref.watch(storyViewModelProvider);

    final seenUsers = storyState.seenUsers;
    return seenUsers.when(
      data: (users) {
        if (users.isEmpty) return [];
        return users.map((user) {
          return ListTile(
            leading: CircleAvatar(
              backgroundImage: NetworkImage(user.profile),
            ),
            title: Text(user.name, style: const TextStyle(color: Colors.white)),
            subtitle: Text(user.phoneNumber, style: const TextStyle(color: Colors.white70)),
          );
        }).toList();
      },
      loading: () => [
        const Center(
          child: CircularProgressIndicator(),
        )
      ],
      error: (e, _) => [
        const SizedBox.shrink(),
      ],
    );
  }

  void _showSeenByBottomSheet() async {
    final vmNotifier = ref.read(storyViewModelProvider.notifier);

    final photoUrls = widget.statusData.photoUrls;

    await vmNotifier.loadSeenUsersFromMap(
      seenByMap: widget.statusData.seenBy,
      photoUrls: photoUrls,
    );



    vmNotifier.pause();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SeenUsersSheet(),
    ).whenComplete(() {
      vmNotifier.play();
    });
  }

  void _onNextStory() {
    final vmNotifier = ref.read(storyViewModelProvider.notifier);
    vmNotifier.onNextStory();

  }

  void _onPreviousStory() {
    final vmNotifier = ref.read(storyViewModelProvider.notifier);
    vmNotifier.onPreviousStory();
  }

  void _onStoryShow(int index) {

    final vmNotifier = ref.read(storyViewModelProvider.notifier);

    vmNotifier.onStoryShow(
      statusId: widget.statusData.statusId,
      imageUrls: widget.statusData.photoUrls,
      index: index,
      isMyStatus: widget.isMyStatus,
    );
  }
  void _onDeleteImage(String imageUrl) async {
    final vm = ref.read(storyViewModelProvider.notifier);

    await vm.deleteImage(
      statusId: widget.statusData.statusId,
      imageUrl: imageUrl,
      currentPhotoUrls: List<String>.from(widget.statusData.photoUrls),
    );

    final updatedUrls = ref.read(storyViewModelProvider).updatedPhotoUrls;

    if (updatedUrls.isNotEmpty && mounted) {
      setState(() {
        widget.statusData.photoUrls
          ..clear()
          ..addAll(updatedUrls);
      });
    }
  }


  @override
  void dispose() {
    super.dispose();

  }

  @override
  Widget build(BuildContext context) {
    ref.listen<StoryState>(storyViewModelProvider, (prev, next) {

      if (next.massage != null) {
        if (!mounted) return;
       AppSnackbar.showSuccess(context, next.massage!);

        ref.read(storyViewModelProvider.notifier);
      }
     else if (next.errorMassage != null) {
        if (!mounted) return;
        AppSnackbar.showError(context, next.errorMassage!);

        ref.read(storyViewModelProvider.notifier);
      }
    else  if (next.infoMassage != null) {
        if (!mounted) return;
        AppSnackbar.showInfo(context, next.infoMassage!);

        ref.read(storyViewModelProvider.notifier);
      }
    });

    final vmNotifier = ref.watch(storyViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          StoryView(
            storyItems: List.generate(
              widget.statusData.photoUrls.length,
                  (index) {
                final url = widget.statusData.photoUrls[index];
                final message = widget.statusData.messages.length > index
                    ? widget.statusData.messages[index]
                    : '';
                return StoryItem.pageImage(
                  url: url,
                  controller: vmNotifier.controller,
                  duration: const Duration(seconds: 8),
                  imageFit: BoxFit.cover,
                  caption: message.isNotEmpty
                      ? Text(
                    message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                  //    backgroundColor: Colors.black45,
                    ),
                  )
                      : null,
                );
              },
            ),
            controller: vmNotifier.controller,
            onStoryShow: (storyItem, index) => _onStoryShow(index),
            onComplete: () => Navigator.pop(context),
          ),

          // Header
          Positioned(
            top: 50,
            left: 16,
            right: 16,
            child: Row(
              children: [

                CircleAvatar(
                  radius: 25,
                  backgroundColor: const Color(0xFFE0E0E0),
                  backgroundImage:widget.statusData.profilePic.isNotEmpty
                      ? CachedNetworkImageProvider(widget.statusData.profilePic)
                      : null,
                  child:widget.statusData.profilePic.isEmpty
                      ? const Icon(Icons.person, size: 30, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.isMyStatus
                            ? "My Status"
                            : widget.statusData.username,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      if (!widget.isMyStatus)
                        Text(
                          widget.statusData.phoneNumber,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12),
                        ),
                    ],
                  ),
                ),
                if (widget.isMyStatus)
                  IconButton(
                    icon: const Icon(Icons.remove_red_eye, color: Colors.white),
                    onPressed: _showSeenByBottomSheet,
                  ),
                if (widget.isMyStatus)
                  IconButton(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    onPressed: () async {

                      vmNotifier.pause();

                      final result = await showModalBottomSheet<bool>(
                        context: context,
                        backgroundColor: Colors.grey[900],
                        shape: const RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        builder: (context) => SafeArea(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                leading: const Icon(Icons.delete, color: Colors.red),
                                title: const Text("delet this image ",
                                    style: TextStyle(color: Colors.white)),
                                onTap: () => Navigator.pop(context, true),
                              ),
                              ListTile(
                                leading: const Icon(Icons.close, color: Colors.white),
                                title:
                                   const Text("Cancel", style: TextStyle(color: Colors.white)),
                                onTap: () => Navigator.pop(context, false),
                              ),

                            ],
                          ),
                        ),
                      );
                      if (!mounted) return;

                      if (result == true) {
                        final index = vmNotifier.currentIndex;
                        if (index < widget.statusData.photoUrls.length) {
                          final imageUrl = widget.statusData.photoUrls[index];

                           _onDeleteImage(imageUrl);

                        }
                      }

                      vmNotifier.play();
                    },
                  ),
              ],
            ),
          ),

          Positioned(
            top: 100,
            left: 0,
            right: 0,
            bottom: 0,
            child: AbsorbPointer(
              absorbing: vmNotifier.isPaused,
              child: Row(
                children: [
                  Expanded(child: GestureDetector(onTap: _onPreviousStory)),
                  Expanded(child: GestureDetector(onTap: _onNextStory)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
