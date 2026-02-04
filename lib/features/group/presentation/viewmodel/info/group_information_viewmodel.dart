
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/group_entity.dart';
import '../../../domain/usecase/info/get_group_data_usecase.dart';
import '../../state/information/group_information_state.dart';
import '../../state/model/member_display_data_model.dart';

class GroupInfoViewModel extends StateNotifier<GroupInfoState> {
  final GetGroupDataUseCase getGroupDataUseCase;
  final currentUserId;

  StreamSubscription<GroupEntity>? _subscription;

  GroupInfoViewModel({required this.getGroupDataUseCase,required this.currentUserId}) : super(GroupInfoState());


  void getGroupData(String groupId) {
    _subscription?.cancel();

    state = state.copyWith(isLoading: true, error: null);

    _subscription = getGroupDataUseCase.execute(groupId).listen(
          (group) {
        state = state.copyWith(groupData: group, isLoading: false);
      },
      onError: (e) {
        state = state.copyWith(error: e.toString(), isLoading: false);
      },
    );
  }
  
  void listenToGroup(String groupId) {
    _subscription?.cancel();
    state = state.copyWith(isLoading: true, error: null);

    _subscription = getGroupDataUseCase.execute(groupId).listen((group) {
      final members = _buildMemberDisplayData(group, currentUserId);
      final bool isOwner = currentUserId == group.ownerUid;
      final bool isAdmin = group.adminUids.contains(currentUserId);
      final bool isMember = group.membersUid.contains(currentUserId);

      state = state.copyWith(
        groupData: group,
        members: members,
        isLoading: false,
        error: null,
        isOwner: isOwner,
        isAdmin: isAdmin,
        isMember: isMember,

      );
    }, onError: (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    });
  }
  List<MemberDisplayData> _buildMemberDisplayData(GroupEntity group, String currentUserId) {
    final List<MemberDisplayData> members = [];

    for (var memberId in group.membersUid) {
      final isOwner = memberId == group.ownerUid;
      final isAdmin = group.adminUids.contains(memberId);

      final List<String> actions = [];
      final currentUserIsOwner = currentUserId == group.ownerUid;
      final currentUserIsAdmin = group.adminUids.contains(currentUserId);

      if (currentUserIsOwner) {
        if (!isAdmin && !isOwner) actions.add('removeMember');
        if (!isAdmin) actions.add('addAdmin');
        if (isAdmin) actions.add('removeAdmin');
      } else if (currentUserIsAdmin && !isOwner) {
        if (!isAdmin) actions.add('removeMember');

      }

      members.add(MemberDisplayData(
        uid: memberId,
        name: '',
        phoneNumber: '',
        profileImage: '',
        isOwner: isOwner,
        isAdmin: isAdmin,
        availableActions: actions,
      ));
    }

    return members;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}