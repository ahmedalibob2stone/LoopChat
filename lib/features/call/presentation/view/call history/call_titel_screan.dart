import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/routes/page_routes.dart';
import '../../provider/call history/call_history_viewmodel_provider.dart';
import '../../provider/group call/viewmodel/creat_call_group_session_viewmodel.dart';
import '../../provider/singel call/viewmodel/create_singel_call_session_viewmodel.dart';
import '../../states/call history/call_history_state.dart';
class CallTile extends ConsumerWidget {
  final CallDisplayModel call;
  final VoidCallback? onDelete;

  const CallTile({
    required this.call,
    this.onDelete,
    super.key,
  });

  IconData _getCallIcon() {
    if (call.status == 'missed') {
      return Icons.call_missed;
    }
    if (call.hasDialled) {
      return Icons.call_made;
    }
    return Icons.call_received;
  }

  Color _getCallIconColor() {
    if (call.status == 'missed') return Colors.red;
    return call.hasDialled ? Colors.green : Colors.blue;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.read(callHistoryViewModelProvider.notifier);

    return Dismissible(
      key: ValueKey("${call.id}_${call.time.millisecondsSinceEpoch}"),
       direction: DismissDirection.horizontal,
      background: _buildCallBackground(),
      secondaryBackground: _buildDeleteBackground(),
      onDismissed: (direction) async {
        if (direction == DismissDirection.endToStart) {
          onDelete?.call();
        } else if (direction == DismissDirection.startToEnd) {
          await _handleCallAction(context, ref);
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            )
          ],
        ),
        child: ListTile(
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading:
          CircleAvatar(
            radius: 28,
            backgroundColor: const Color(0xFFE0E0E0),
            backgroundImage:call.imageUrl.isNotEmpty
                ? CachedNetworkImageProvider(call.imageUrl)
                : const AssetImage('assets/placeholder.png') as ImageProvider,
            child: call.imageUrl.isEmpty
                ? const Icon(Icons.person, size: 30, color: Colors.white)
                : null,
          ),

          title: Text(
            call.name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          subtitle: Row(
            children: [
              Icon(
                _getCallIcon(),
                color: _getCallIconColor(),
                size: 18,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${call.isVideo ? "Video Call" : "Voice Call"} • ${vm.formatDateTimeForUI(call.time)}',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ),
            ],
          ),
          trailing: Icon(
            call.isVideo ? Icons.videocam : Icons.call,
            color: call.isVideo ? Colors.blue : Colors.green,
          ),
        ),
      ),
    );
  }

  Widget _buildCallBackground() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.green,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: const Icon(Icons.call, color: Colors.white, size: 28),
    );
  }

  Widget _buildDeleteBackground() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: const Icon(Icons.delete, color: Colors.white, size: 28),
    );
  }

  Future<void> _handleCallAction(BuildContext context, WidgetRef ref) async {
    final singleCallVM = ref.read(CraeteSingleCallVMProvider.notifier);
    final groupCallVM = ref.read(craetGroupCallVMProvider.notifier);

    final displayName = call.name;
    final displayPic = call.imageUrl;

    if (!call.isGroup) {
      if (call.isVideo) {
        await singleCallVM.startSingleCall(
          receiverId: call.receiverId!,
          isVideo: true,
          receiverName: displayName,
          receiverProfile: displayPic,
        );
        if (context.mounted) {
          Navigator.pushNamed(
            context,
            PageRouter.OutgoingCallScreen,
            arguments: {
              'receiverName': displayName,
              'receiverPic': displayPic,
              'isVideo': true,
              'receiverId': call.receiverId!,
            },
          );
        }
      } else {
        await singleCallVM.startSingleCall(
          receiverId: call.receiverId!,
          isVideo: false,
          receiverName: displayName,
          receiverProfile: displayPic,
        );
        if (context.mounted) {
          Navigator.pushNamed(
            context,
            PageRouter.SingleCallCallerScreen,
            arguments: {
              'receiverName': displayName,
              'receiverProfile': displayPic,
            },
          );
        }
      }
    } else {
      await groupCallVM.startGroupCall(
        groupId: call.id,
        groupName: displayName,
        membersUid: call.membersUid ?? [],
        isVideo: true,
        groupPic: displayPic,
      );
      if (context.mounted) {
        Navigator.pushNamed(
          context,
          PageRouter.GroupOutgoingCallScreen,
          arguments: {
            'groupName': displayName,
            'groupProfilePic': displayPic,
            'isVideo': true,
          },
        );
      }
    }
  }


}
