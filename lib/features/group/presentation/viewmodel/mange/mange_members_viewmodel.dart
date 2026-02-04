import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/utilities/error/map_exception_to_massage.dart';
import '../../../../../core/utilities/network/check_internet.dart';
import '../../../../user/domain/entities/user_entity.dart';
import '../../../domain/entities/group_entity.dart';

import '../../../domain/usecase/info/get_group_data_usecase.dart';
import '../../../domain/usecase/manage/add_admin_usecase.dart';
import '../../../domain/usecase/manage/add_users_usecase.dart';
import '../../../domain/usecase/manage/delete_group_usecase.dart';
import '../../../domain/usecase/manage/delete_member_usecase.dart';
import '../../../domain/usecase/manage/leave_group_usecase.dart';
import '../../../domain/usecase/manage/remove_admin_usecase.dart';
import '../../state/manage/manage_members_state.dart';

class MangeMembersViewmodel extends StateNotifier<MangeMembersState> {
  final AddUsersToGroupUseCase addMembersUseCase;
  final DeleteMemberFromGroupUseCase removeMemberUseCase;
  final AddAdminUseCase addAdminUseCase;
  final RemoveAdminUseCase removeAdminUseCase;
  final GetGroupDataUseCase getGroupDataUseCase;
  final String currentUserId;
  StreamSubscription<GroupEntity>? _groupSub;
  final DeleteGroupUseCase deleteGroupUseCase;
  final LeaveGroupUseCase leaveGroupUseCase;


  MangeMembersViewmodel({
    required this.addMembersUseCase,
    required this.removeMemberUseCase,
    required this.addAdminUseCase,
    required this.removeAdminUseCase,
    required this.getGroupDataUseCase,
    required this.currentUserId,
    required this.deleteGroupUseCase,
    required this.leaveGroupUseCase,


  }) : super(const MangeMembersState());

  MapExceptionToMassage _mapExceptionToMassage=MapExceptionToMassage();
  CheckInternetConnection checkInternetConnection=CheckInternetConnection();

  void selectUser(int index, UserEntity user) {
    final updatedIndexes = Set<int>.from(state.selectedContactsIndex);
    final updatedUsers = List<UserEntity>.from(state.selectedContacts);

    if (updatedIndexes.contains(index)) {
      updatedIndexes.remove(index);
      updatedUsers.remove(user);
    } else {
      updatedIndexes.add(index);
      updatedUsers.add(user);
    }

    state = state.copyWith(
      selectedContactsIndex: updatedIndexes,
      selectedContacts: updatedUsers,
    );
  }

  Future<void> addNewUser(String groupId) async {
    if (state.selectedContacts.isEmpty) {
      state = state.copyWith(errorMessage: 'Please select at least one contact.');
      return;
    }

    if (!await checkInternetConnection.checkInternet()) {
      state = state.copyWith(errorMessage: "No internet connection.");
      return;
    }

    state =
        state.copyWith(isLoading: true, errorMessage: null, successMessage: null);
    try {
      await addMembersUseCase.execute(
        selectedContacts: state.selectedContacts,
        groupId: groupId,
      );

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Members added successfully.',
        selectedContacts: [],
        selectedContactsIndex: {},
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to add members: ${_mapExceptionToMassage.mapExceptionToMessage(e)}',
      );
    }
  }

  Future<void> removeUser(String groupId, String memberId) async {
    if (!await checkInternetConnection.checkInternet()) {
      state = state.copyWith(errorMessage: "No internet connection.");
      return;
    }

    state =
        state.copyWith(isLoading: true, errorMessage: null, successMessage: null);
    try {
      await removeMemberUseCase.execute(
        groupId: groupId,
        memberId: memberId,
      );
      state = state.copyWith(
          isLoading: false, successMessage: 'Member removed successfully.');
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to remove member: ${_mapExceptionToMassage.mapExceptionToMessage(e)}',
      );
    }
  }

  Future<void> addAdmin(String groupId, String userId) async {
    if (!await checkInternetConnection.checkInternet()) {
      state = state.copyWith(errorMessage: "No internet connection.");
      return;
    }

    state =
        state.copyWith(isLoading: true, errorMessage: null, successMessage: null);
    try {
      await addAdminUseCase.execute(groupId: groupId, adminUid: userId);
      state =
          state.copyWith(isLoading: false, successMessage: 'Admin added successfully.');
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to add admin: ${_mapExceptionToMassage.mapExceptionToMessage(e)}',
      );
    }
  }

  Future<void> removeAdmin(String groupId, String userId) async {
    if (!await checkInternetConnection.checkInternet()) {
      state = state.copyWith(errorMessage: "No internet connection.");
      return;
    }

    state =
        state.copyWith(isLoading: true, errorMessage: null, successMessage: null);
    try {
      await removeAdminUseCase.execute(groupId: groupId, adminUid: userId);
      state =
          state.copyWith(isLoading: false, successMessage: 'Admin removed successfully.');
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to remove admin: ${_mapExceptionToMassage.mapExceptionToMessage(e)}',
      );
    }
  }

  Future<void> onMemberActionSelected({
    required String action,
    required String groupId,
    required String userId,
  }) async {
    if (!await checkInternetConnection.checkInternet()) {
      state = state.copyWith(errorMessage: "No internet connection.");
      return;
    }

    state =
        state.copyWith(isLoading: true, errorMessage: null, successMessage: null);
    try {
      if (action == 'removeMember') {
        await removeMemberUseCase.execute(groupId: groupId, memberId: userId);
        state = state.copyWith(successMessage: 'Member removed successfully.');
      } else if (action == 'addAdmin') {
        await addAdminUseCase.execute(groupId: groupId, adminUid: userId);
        state = state.copyWith(successMessage: 'Admin added successfully.');
      } else if (action == 'removeAdmin') {
        await removeAdminUseCase.execute(groupId: groupId, adminUid: userId);
        state = state.copyWith(successMessage: 'Admin removed successfully.');
      }
    } catch (e) {
      state = state.copyWith(errorMessage: _mapExceptionToMassage.mapExceptionToMessage(e));
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
  Future<void> handleGroupExitOrDelete({
    required String groupId,
    required bool isOwner,
    required bool  isMember,

  }) async {
    if (!await checkInternetConnection.checkInternet()) {
      state = state.copyWith(errorMessage: "No internet connection.");
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null, successMessage: null);

    try {
      if (isOwner) {
        await deleteGroupUseCase.execute(groupId);
        state = state.copyWith(successMessage: "Group deleted successfully",
      );
      } if(isMember){
        await leaveGroupUseCase.execute(groupId);
        state = state.copyWith(successMessage: "Group left successfully",
           );
      }
      state = state.copyWith(isLoading: false);

    } catch (e) {
      state = state.copyWith(errorMessage: _mapExceptionToMassage.mapExceptionToMessage(e));
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }



  @override
  void dispose() {
    _groupSub?.cancel();
    super.dispose();
  }
}