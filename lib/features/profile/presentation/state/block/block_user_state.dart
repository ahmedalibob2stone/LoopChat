import '../../../../user/domain/entities/user_entity.dart';
import '../../../domain/entities/block/block_user_model.dart';

enum BlockUserStatus {
  initial,
  loading,
  blockedSuccessfully,
  unblockedSuccessfully,
  blockFailed,
  unblockFailed,
  clearMessagesSuccess,
  clearMessagesFailed,
  noInternet,
  error,
}

class BlockUserState {
  final BlockUserStatus status;
  final List<UserEntity> blockedContacts;
  final List <BlockEntity> block;
  final String errorMessage;
  final String successMessage;
  final bool isLoading;
  final String blockedId;
  const BlockUserState({
    this.status = BlockUserStatus.initial,
    this.blockedContacts = const [],
    this.block = const [],
    this.errorMessage = '',
    this.successMessage = '',
    this.isLoading = false,
    this.blockedId='',
  });

  BlockUserState copyWith({
    BlockUserStatus? status,
    List<UserEntity>? blockedContacts,
    List <BlockEntity>? block,
    String? errorMessage,
    String? successMessage,
    bool? isLoading,
    String? blockedId,

  }) {
    return BlockUserState(
      status: status ?? this.status,
      blockedContacts: blockedContacts ?? this.blockedContacts,
      block: block ?? this.block,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
      isLoading: isLoading ?? this.isLoading,
      blockedId: blockedId ?? this.blockedId,

    );
  }
}