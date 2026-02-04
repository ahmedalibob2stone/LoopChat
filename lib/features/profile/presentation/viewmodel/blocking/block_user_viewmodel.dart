import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/utilities/error/map_exception_to_massage.dart';
import '../../../../../core/utilities/network/check_internet.dart';


import '../../../domain/usecase/blocking/block_user_usecase.dart';
import '../../../domain/usecase/blocking/get_blocked_users_usecase.dart';
import '../../../domain/usecase/blocking/is_blocked_me_user_usecase.dart';
import '../../../domain/usecase/blocking/unblock_user_usecase.dart';
import '../../../domain/usecase/blocking/clear_massage_usecase.dart';
import '../../../domain/usecase/blocking/is_blocked_users_usecase.dart';
import '../../state/block/block_user_state.dart';



class BlockUserViewModel extends StateNotifier<BlockUserState> {
  final BlockUserUseCase blockUserUseCase;
  final UnblockUserUseCase unblockUserUseCase;
  final ClearMessagesUseCase clearMessagesUseCase;
  final IsBlockedUsersUseCase isblockUserUseCase;
  final IsBlockedMeUsersUseCase isblockMeUserUseCase;
  final GetBlockedUsersUseCase getBlockedUsersUseCase;
  final currentUserUid;
  BlockUserViewModel({
    required this.blockUserUseCase,
    required this.unblockUserUseCase,
    required this.clearMessagesUseCase,
    required this.isblockUserUseCase,
    required this.getBlockedUsersUseCase,
    required this.isblockMeUserUseCase,
    required this.currentUserUid,
  }) : super(const BlockUserState());
  CheckInternetConnection checkInternetConnection=CheckInternetConnection();



  MapExceptionToMassage _mapExceptionToMassage=MapExceptionToMassage();


  Future<void> loadBlockedContacts() async {
    if (state.blockedContacts.isNotEmpty || state.status == BlockUserStatus.loading) return;

    try {
      final blockedList = await getBlockedUsersUseCase.execute();

      state = state.copyWith(
        status: BlockUserStatus.initial,
        blockedContacts: blockedList,
      );
    } catch (e) {
      state = state.copyWith(
        status: BlockUserStatus.blockFailed,
        errorMessage: _mapExceptionToMassage.mapExceptionToMessage(e),
      );
    }
  }
  bool isUserBlockedLocally(String userId) {
    return state.blockedContacts.any((u) => u.uid == userId);
  }

  Future<void> blockUser({
    required String blockedUserId,
  }) async {
    if (!await checkInternetConnection.checkInternet()) {
      state = state.copyWith(
        errorMessage: "Network error: please check your connection",
        isLoading: false,
      );
      return;
    }

    try {
      state = state.copyWith(isLoading: true);
      final blockedId =  await blockUserUseCase.execute( blockedUserId: blockedUserId);
      if (!mounted) return;
      state = state.copyWith(blockedId: blockedId);

      await loadBlockedContacts();
      if (!mounted) return;

      state = state.copyWith(
          status: BlockUserStatus.blockedSuccessfully,
          successMessage: 'User blocked and messages cleared successfully.',
         // blockedContacts: updatedList,

          isLoading: false
      );
    } catch (e) {
      if (!mounted) return;

      state = state.copyWith(
        status: BlockUserStatus.blockFailed,
        errorMessage:_mapExceptionToMassage.mapExceptionToMessage(e),
        isLoading: false,
      );
    }
  }

  Future<void> unblockUser({
    required String blockedUserId}) async {
    if (!await checkInternetConnection.checkInternet()) {
      state = state.copyWith(
        errorMessage: "Network error: please check your connection",
        isLoading: false,
      );
      return;
    }

    try {
      state = state.copyWith(isLoading: true);

      await unblockUserUseCase.call( blockedUserId:blockedUserId , blockedId: state.blockedId);
      if (!mounted) return; // ✅ مهم

      await loadBlockedContacts();
      if (!mounted) return; // ✅ مهم

      state = state.copyWith(
        status: BlockUserStatus.unblockedSuccessfully,
        successMessage: 'User unblocked successfully.',
        isLoading: false,

      );
    } catch (e) {
      if (!mounted) return; // ✅ مهم

      state = state.copyWith(
        status: BlockUserStatus.unblockFailed,
        errorMessage: _mapExceptionToMassage.mapExceptionToMessage(e),
        isLoading: false,

      );
    }
  }



  Stream<bool> isUserBlockedMeStream(String otherUserId) {
    return isblockMeUserUseCase.isBlockedMeStream(otherUserId);
  }
  bool isUserBlocked(String userId) {
    return state.blockedContacts.any((u) => u.uid == userId);
  }

  void clearMessage() {
    state = state.copyWith(successMessage: '', errorMessage: '');
  }

  void resetState() {
    state = const BlockUserState();
  }
}

