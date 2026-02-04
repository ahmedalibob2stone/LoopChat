import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/profile/presentation/screan/report/report_dialog_widget.dart';
import 'package:loopchat/core/utilities/snackbar/app_snackbar.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/page_routes.dart';
import '../../../../core/widgets/loading/loading_widget.dart';
import '../../../call/presentation/provider/singel call/viewmodel/create_singel_call_session_viewmodel.dart';
import '../../../contact/presentation/provider/stream/gat_app_contact_stream_provider.dart';
import '../../../settings/presentation/provider/privacy/last seen and online/vm/provider.dart';
import '../../../user/presentation/provider/profile/user_profile_viewmodel_provider.dart';
import '../../../user/presentation/provider/vm/status/provider.dart';
import '../provider/block/vm/viewmodel_provider.dart';
import '../provider/disappearing message/provider.dart';
import '../provider/lock/viewmodel/provider.dart';
import '../provider/report/vm/provider.dart';
import '../state/block/block_user_state.dart';
import '../state/lock/chat_lock_state.dart';
import '../state/report/report_state.dart';
import '../viewmodel/disappearing message/disappearing_message_viewmodel.dart';

import 'block/block_user_titel.dart';
import 'lock chat/lock_chat_titel_screan.dart';

class ProfileChat extends ConsumerStatefulWidget {
  const ProfileChat({
    Key? key,
    required this.name,
    required this.uid,
    required this.profilePic,

  }) : super(key: key);

  final String name;
  final String uid;
  final String profilePic;
  @override
  ConsumerState<ProfileChat> createState() => _ProfileChatState();
}

class _ProfileChatState extends ConsumerState<ProfileChat> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userProfileViewModelProvider.notifier)
          .loadUserProfile(otherUserId: widget.uid);


      Future.microtask(() async {
          final contacts = await ref.read(someProvider(widget.uid)).call();
          ref.read(lastSeenAndOnlineViewModelProvidering(widget.uid).notifier)
              .loadDataForUser(widget.uid, contacts);

      });
      ref.read(lastSeenAndOnlineViewModelProvidering(widget.uid).notifier)
          .loadDataForUser(widget.uid, []);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<BlockUserState>(
      blockUserViewModelProvider,
          (previous, next) {
        if (next.successMessage.isNotEmpty) {
          AppSnackbar.showSuccess(context, next.successMessage);
          ref.read(blockUserViewModelProvider.notifier).clearMessage();
        }
        if (next.errorMessage.isNotEmpty) {
          AppSnackbar.showError(context, next.errorMessage);
          ref.read(blockUserViewModelProvider.notifier).clearMessage();
        }
      },
    );

    ref.listen<ReportState>(
      reportViewModelProvider,
          (previous, next) {
        if (next.successMessage != null) {
          AppSnackbar.showError(context, next.errorMessage!);
          ref.read(reportViewModelProvider.notifier).clearMessages();
        } else if (next.errorMessage != null) {
          AppSnackbar.showError(context, next.successMessage!);
          ref.read(reportViewModelProvider.notifier).clearMessages();
        }
      },
    );

    ref.listen<ChatLockState>(chatLockViewModelProvider(widget.uid), (prev, next) {
      if (prev?.isAuthenticating == true && next.isAuthenticating == false) {
        if (next.errorMessage == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(next.errorMessage!)),
          );
          ref.read(chatLockViewModelProvider(widget.uid).notifier).clearMessages();
        }
        if (next.successMessage != null)
        {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(next.successMessage!)),
          );
          ref.read(chatLockViewModelProvider(widget.uid).notifier).clearMessages();
        }
      }
    });

    ref.listen<DisappearingMessageState>(
      disappearingMessageControllerProvider,
          (previous, next) {
        if (next.errorMessage != null && next.errorMessage != previous?.errorMessage) {
          AppSnackbar.showError(context, next.errorMessage!);
        } else if (next.lastOperationSuccess && next.lastOperationSuccess != previous?.lastOperationSuccess) {
          AppSnackbar.showSuccess(context, "Update successful settings");
        }
      },
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: AppColors.kkPrimaryColor),
        ),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Consumer(
                builder: (context, ref, _) {
                  final userProfileState = ref.watch(userProfileViewModelProvider);

                  if (userProfileState.isLoading) return const Loading();
                  if (userProfileState.error.isNotEmpty)
                    return Center(child: Text('Error: ${userProfileState.error}'));
                  if (userProfileState.user == null) return const SizedBox();

                  final user = userProfileState.user!;

                  return Column(
                    children: [

                      CircleAvatar(
                        radius: 70,
                        backgroundColor: const Color(0xFFE0E0E0),
                        backgroundImage:user.profile.isNotEmpty
                            ? CachedNetworkImageProvider(user.profile)
                            : null,
                        child: user.profile.isEmpty
                            ? const Icon(Icons.person, size: 50, color: Colors.white)
                            : null,
                      )
,
                      const SizedBox(height: 10),
                      Text(user.name,
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87)),

                      const SizedBox(height: 6),
                      Text(user.phoneNumber,
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87)),
                      const SizedBox(height: 4),
                      Text(
                        user.statu,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                          fontSize: 15,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              Consumer(
                builder: (context, ref, _) {
                  final userStatusState = ref.watch(userStatusViewModelProvider);

                  if (userStatusState.isBlocked) {
                    return const SizedBox();
                  }

                  String text = '';
                  if (userStatusState.isOnline) {
                    text = 'Online';
                  } else if (userStatusState.lastSeen.isNotEmpty) {
                    text = userStatusState.lastSeen;
                  }

                  return Text(
                    text,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildIconButton(
                    icon: Icons.call,
                    onPressed: () async {
                      final singleCallVM = ref.read(CraeteSingleCallVMProvider.notifier);

                      singleCallVM.startSingleCall(
                        receiverId: widget.uid,
                        isVideo: false,
                        receiverName:widget.name ,
                        receiverProfile: widget.profilePic,
                      );
                      if (mounted) {

                        Navigator.pushNamed(
                          context,
                          PageRouter.SingleCallCallerScreen,
                          arguments: {
                            'receiverName': widget.name,
                            'receiverProfile': widget.name,
                          },
                        );

                      }
                    },

                    screenWidth: MediaQuery.of(context).size.width,
                  ),

                    _buildIconButton(
                    icon: Icons.video_call,
                      onPressed: () async {
                          final singleCallVM = ref.read(CraeteSingleCallVMProvider.notifier);

                          singleCallVM.startSingleCall(
                            receiverId: widget.uid,
                            isVideo: true,
                            receiverName: widget.name,
                            receiverProfile: widget.profilePic,
                          );
                          if (mounted) {

                            Navigator.pushNamed(
                                context,
                                PageRouter.OutgoingCallScreen,
                                arguments:{
                                  'receiverName':widget.name,
                                  'receiverPic':widget.profilePic,
                                  'isVideo':true,
                                  'receiverId':widget.uid,
                                }
                            );
                          }

                      },

                      screenWidth: MediaQuery.of(context).size.width,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(color: Colors.black87, thickness: 0.5),
              buildListTile(
                icon: Icons.enhanced_encryption,
              title: "Encryption",
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    PageRouter.Encryption_Info_Screen,
                    arguments: {},
                  );
                },
              ),
                Consumer(
                  builder: (context, ref, _) {
                    final vm = ref.watch(disappearingMessageControllerProvider);
                    return buildListTile(
                      icon: Icons.hide_source_rounded,
                      title: "Disappearing messages",
                      subtitle: vm.currentSetting == null
                          ? (vm.isLoading ? "Loading..." : "No setting found")
                          : vm.currentSetting!.isEnabled
                          ? "On - ${vm.currentSetting!.durationInHours ~/ 24} days"
                          : "Off",
                      onTap: () async {
                        Navigator.pushNamed(
                          context,
                          PageRouter.DisappearingMessageScreen,
                          arguments: {
                            'chatId': widget.uid,
                          },
                        );
                      },
                    );
                  },
                ),
              LockChatTile(chatId: widget.uid),
              const Divider(color: Colors.black87, thickness: 0.5),
              BlockToggleButton(
                otherUserId: widget.uid,
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.orange.shade200.withOpacity(0.5),
                          blurRadius: 6,
                          offset: const Offset(0, 3))
                    ],
                  ),
                  child: const Icon(Icons.report, color: Colors.orange, size: 22),
                ),
                title: const Text(
                  'Report User',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.orange,
                  ),
                ),
                onTap: () => _showReportDialog(context, ref, widget.name, widget.uid),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required Function() onPressed,
    required double screenWidth,
  }) {
    return Padding(
      padding: EdgeInsets.all(screenWidth * 0.05),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        elevation: 4,
        shadowColor: Colors.grey.withOpacity(0.4),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(icon, color: AppColors.kkPrimaryColor, size: 26),
          ),
        ),
      ),
    );
  }

  Widget buildListTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Color titleColor = Colors.black,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.kkPrimaryColor),
      title: Text(
        title,
        style: TextStyle(color: titleColor, fontWeight: FontWeight.w500, fontSize: 16),
      ),
      subtitle: subtitle != null ? Text(subtitle) : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      tileColor: Colors.grey.shade50,
      hoverColor: Colors.grey.shade200,
      visualDensity: VisualDensity.compact,
    );
  }

  void _showReportDialog(
      BuildContext context,
      WidgetRef ref,
      String reportedUserName,
      String reportedUserId,
      ) {
    ref.read(reportViewModelProvider.notifier).clearMessages();

    showDialog(
      context: context,
      builder: (context) {
        return ReportDialog(
          reportedUserName: reportedUserName,
          reportedUserId: reportedUserId,
          onCancel: () => Navigator.of(context).pop(),
        );
      },
    );
  }
}
