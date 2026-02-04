import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/utilities/error/map_exception_to_massage.dart';
import '../../../domain/usecase/lock/Ischat_locked_usecase.dart';
import '../../../domain/usecase/lock/authanticate_usecase.dart';
import '../../../domain/usecase/lock/lock_chat_usecase.dart';
import '../../../domain/usecase/lock/unlock_chat_usecase.dart';
import '../../state/lock/chat_lock_state.dart';


class ChatLockViewModel extends StateNotifier<ChatLockState> {
  final IsChatLockedUseCase isChatLockedUseCase;
  final LockChatUseCase lockChatUseCase;
  final UnlockChatUseCase unlockChatUseCase;
  final AuthenticateUseCase authenticateUseCase;

  ChatLockViewModel({
    required this.isChatLockedUseCase,
    required this.lockChatUseCase,
    required this.unlockChatUseCase,
    required this.authenticateUseCase,
  }) : super(ChatLockState(isLocked: false, isLoading:false));

  MapExceptionToMassage _mapExceptionToMassage=MapExceptionToMassage();

  Future<void> loadLockState(String chatId) async {
    state = state.copyWith(isLoading: true, errorMessage: null, successMessage: null);
    try {
      final isLocked = await isChatLockedUseCase.call(chatId);
      state = state.copyWith(isLocked: isLocked, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: _mapExceptionToMassage.mapExceptionToMessage(e));
    }
  }
  Future<void> lockChat(String chatId) async {
    state = state.copyWith(isLoading: true, errorMessage: null, successMessage: null);
    try {
      final verified = await authenticateUseCase.call();
      if (!verified) {
        state = state.copyWith(isLoading: false, errorMessage: 'Biometric authentication failed');
        return;
      }
      await lockChatUseCase.call(chatId);
      state = state.copyWith(isLocked: true, isLoading: false, successMessage: 'Successful lock chat');
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: _mapExceptionToMassage.mapExceptionToMessage(e));
    }
  }
  Future<void> lockChatWithoutAuth(String chatId) async {
    state = state.copyWith(isLoading: true, errorMessage: null, successMessage: null);
    try {
      await lockChatUseCase.call(chatId);
      state = state.copyWith(isLocked: true, isLoading: false, successMessage: 'Successful lock chat');
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: _mapExceptionToMassage.mapExceptionToMessage(e));
    }
  }


  Future<void> unlockChat(String chatId) async {
    state = state.copyWith(isLoading: true, errorMessage: null, successMessage: null);
    try {
      final verified = await authenticateUseCase.call();
      if (!verified) {
        state = state.copyWith(isLoading: false, errorMessage: 'Biometric authentication failed');
        return;
      }
      await unlockChatUseCase.call(chatId);
      state = state.copyWith(isLocked: false, isLoading: false, successMessage: 'Successful unlock chat');
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage:_mapExceptionToMassage.mapExceptionToMessage(e));
    }
  }
  Future<void> authenticateAndToggleLock(String chatId) async {
    state = state.copyWith(isAuthenticating: true, errorMessage: null, successMessage: null);

    try {
      final verified = await authenticateUseCase.call();
      if (!verified) {
        state = state.copyWith(
          isAuthenticating: false,
          errorMessage: 'Authentication failed',
        );
        return;
      }

      await toggleLock(chatId);

      state = state.copyWith(
        isAuthenticating: false,
        successMessage: state.isLocked ? 'Chat locked' : 'Chat unlocked',
      );
    } catch (e) {
      state = state.copyWith(
        isAuthenticating: false,
        errorMessage: 'Authentication failed',
      );
    }
  }

  Future<void> _performLockAction({
    required String chatId,
    required bool lock,
    required String successMsg,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null, successMessage: null);
    try {
      final verified = await authenticateUseCase.call();
      if (!verified) {
        state = state.copyWith(isLoading: false, errorMessage: 'Biometric authentication failed');
        return;
      }

      if (lock) {
        await lockChatUseCase.call(chatId);
      } else {
        await unlockChatUseCase.call(chatId);
      }

      state = state.copyWith(isLocked: lock, isLoading: false, successMessage: successMsg);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage:_mapExceptionToMassage.mapExceptionToMessage(e));
    }
  }
  Future<void> toggleLock(String chatId) async {
    if (state.isLocked) {
      await unlockChat(chatId);
    } else {
      await lockChat(chatId);
    }
  }

  void clearMessages() {
    state = state.copyWith(errorMessage: null, successMessage: null);
  }
}
