import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:loopchat/features/chat/presentaion/screan/chat/widgets/bottom%20file/bottom_file_for_chat.dart';
import 'package:loopchat/features/chat/presentaion/screan/chat/widgets/chat%20list/chat_list.dart';
import 'package:marquee/marquee.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/routes/page_routes.dart';
import '../../../../call/presentation/provider/group call/viewmodel/creat_call_group_session_viewmodel.dart';
import '../../../../call/presentation/provider/singel call/viewmodel/create_singel_call_session_viewmodel.dart';
import '../../../../group/presentation/provider/viewmodel/info/group_info_stream_provider.dart';
import '../../../../user/presentation/provider/vm/status/provider.dart';
import '../../../../user/presentation/provider/stream_provider/stream_providers.dart';



class MobileChatScreen extends ConsumerStatefulWidget {
  final String name;
  final String uid;
  final bool isGroupChat;

  final String profilePic;
  final List<String>? members;

  const MobileChatScreen({
    Key? key,
    required this.name,
    required this.uid,
    required this.isGroupChat,

    required  this.profilePic,
    this.members,
  }) : super(key: key);

  @override
  ConsumerState<MobileChatScreen> createState() => _MobileChatScreenState();
}

class _MobileChatScreenState extends ConsumerState<MobileChatScreen> {
  late final userStatusVM = ref.read(userStatusViewModelProvider.notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (userStatusVM.currentUserId != widget.uid) {
        userStatusVM.subscribeLastSeen(widget.uid);
        userStatusVM.subscribeOnlineStatus(widget.uid);
       userStatusVM.updateStatus(true);
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLargeScreen = MediaQuery.of(context).size.width > 600;

    return widget.isGroupChat
        ? _buildGroupChat(isLargeScreen)
        : _buildSingleChat(isLargeScreen);
  }


  Widget _buildGroupChat(bool isLargeScreen) {
    final groupState = ref.watch(groupInformationViewModelProvider(widget.uid));

    if (groupState.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.black)),
      );
    } else if (groupState.error != null) {
      return Scaffold(
        body: Center(child: Text(groupState.error!)),
      );
    } else if (groupState.groupData == null) {
      return const Scaffold(
        body: Center(child: Text('Group not found or has been deleted')),
      );
    }

    final group = groupState.groupData!;
    final members = widget.members ?? group.membersUid;

    return _buildChatScreen(
      displayName: group.name,
      displayPic: group.groupPic,
      members: members,
      isLargeScreen: isLargeScreen,
    );
  }

  Widget _buildSingleChat(bool isLargeScreen) {
    final otherUserAsync = ref.watch(otherUserStreamProvider(widget.uid));

    return otherUserAsync.when(
      data: (otherUser) {
        final displayName = otherUser?.name ?? 'User';
        final displayPic = otherUser?.profile ?? '';
        return _buildChatScreen(
          displayName: displayName,
          displayPic: displayPic,
          members: null,
          isLargeScreen: isLargeScreen,
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.amber)),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Error loading user: $e')),
      ),
    );
  }


  Widget _buildChatScreen({
    required String displayName,
    required String displayPic,
    required List<String>? members,
    required bool isLargeScreen,
  }) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.kkPrimaryColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,color: Colors.white,),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            _buildProfileAvatar(displayPic, isLargeScreen),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: TextStyle(
                      fontSize: isLargeScreen ? 20 : 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (!widget.isGroupChat)
                    _buildUserStatusMarquee(),
                ],
              ),
            ),
          ],
        ),
        actions: _buildActionButtons(displayName, displayPic, members, isLargeScreen),
      ),
      body: Column(

        children: [
          Expanded(
            child: ChatList(
              chatId: widget.uid,
              isGroupChat: widget.isGroupChat,
            ),
          ),
          SafeArea(
            child: BottomFileForChat(
              chatId: widget.uid,
              isGroupChat: widget.isGroupChat,
              username: widget.name,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileAvatar(String displayPic, bool isLargeScreen) {
    return GestureDetector(
      onTap: () {
        _navigateToProfile(displayPic);
      },
      child: CircleAvatar(
        radius: isLargeScreen ? 30 : 20,
        backgroundImage: displayPic.isNotEmpty ? CachedNetworkImageProvider(displayPic) : null,
        child: displayPic.isNotEmpty ? null : const Icon(Icons.person, size: 30, color: Colors.white),
        backgroundColor: Colors.grey.withOpacity(0.3),
      ),
    );
  }

  Widget _buildUserStatusMarquee() {
    return Consumer(
      builder: (context, ref, _) {
        final userStatusState = ref.watch(userStatusViewModelProvider);

        String statusText = '';
        if (userStatusState.isBlocked) {
          statusText = 'Blocked';
        } else if (userStatusState.isOnline) {
          statusText = 'Online';
        } else if (userStatusState.lastSeen.isNotEmpty) {
          statusText = 'Last Seen: ${userStatusState.lastSeen}';
        } else {
          statusText = 'Unavailable';
        }

        return SizedBox(
          height: 20,
          child: Marquee(
            text: statusText,
            style: const TextStyle(fontSize: 12,color: Colors.white,),
            blankSpace: 30,
            velocity: 30,
            pauseAfterRound: const Duration(seconds: 1),
            startPadding: 10,
            accelerationDuration: const Duration(seconds: 1),
            accelerationCurve: Curves.easeIn,
            decelerationDuration: const Duration(milliseconds: 800),
            decelerationCurve: Curves.easeOut,
          ),
        );
      },
    );
  }


  List<Widget> _buildActionButtons(
      String displayName, String displayPic, List<String>? members, bool isLargeScreen) {
    return [
      IconButton(
        onPressed: () => _startCall(isVideo: true, isGroup: widget.isGroupChat, members: members, displayName: displayName, displayPic: displayPic),
        icon: Icon(Icons.video_call, size: isLargeScreen ? 30 : 24,color: Colors.white,),
      ),
      if (!widget.isGroupChat)
        IconButton(
          onPressed: () => _startCall(isVideo: false, isGroup: false, members: null, displayName: displayName, displayPic: displayPic),
          icon: Icon(Icons.call, size: isLargeScreen ? 30 : 24,color: Colors.white,),
        ),
      IconButton(
        onPressed: () {},
        icon: Icon(Icons.more_vert, size: isLargeScreen ? 30 : 24,color: Colors.white,),
      ),
    ];
  }


  void _navigateToProfile(String displayPic) {
    if (widget.isGroupChat) {
      Navigator.pushNamed(
        context,
        PageRouter.Profile_group,
        arguments: {
          'groupId': widget.uid,
          'members': widget.members ?? [],
          'isGroupChat': true,
        },
      );
    } else {
      Navigator.pushNamed(
        context,
        PageRouter.Profile_Chat,
        arguments: {
          'uid': widget.uid,
          'name': widget.name,
          'profile': widget.profilePic,
          'isGroupChat': false,
        },
      );
    }
  }

  void _startCall({
    required bool isVideo,
    required bool isGroup,
    List<String>? members,
    required String displayName,
    required String displayPic,
  }) {
    if (isGroup) {
      final groupCallVM = ref.read(craetGroupCallVMProvider.notifier);
      groupCallVM.startGroupCall(
        groupId: widget.uid,
        groupName: displayName,
        membersUid: members ?? [],
        isVideo: isVideo,
        groupPic: displayPic,
      );
      Navigator.pushNamed(
        context,
        PageRouter.GroupOutgoingCallScreen,
        arguments: {
          'groupName': displayName,
          'groupProfilePic': displayPic,
          'isVideo': isVideo,
        },
      );
    } else {
      final singleCallVM = ref.read(CraeteSingleCallVMProvider.notifier);
      singleCallVM.startSingleCall(
        receiverId: widget.uid,
        isVideo: isVideo,
        receiverName: displayName,
        receiverProfile: widget.profilePic,
      );
      Navigator.pushNamed(
        context,
        isVideo ? PageRouter.OutgoingCallScreen : PageRouter.SingleCallCallerScreen,
        arguments: {
          'receiverName': displayName,
          'receiverPic':  widget.profilePic,
          'receiverId': widget.uid,
          'isVideo': isVideo,

        },
      );
    }
  }
}