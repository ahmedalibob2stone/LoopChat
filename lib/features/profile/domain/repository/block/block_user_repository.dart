


import '../../../../user/data/user_model/user_model.dart';

abstract class BlockUserRepository {
  Future<String> blockUser({
    required String currentUserId,
    required String blockedUserId,
   // required String blockedId
  });

  Future<void> unblockUser({
    required String currentUserId,
    required String blockedUserId,
   required String blockedId,

  });

  Stream<bool> isBlockedMeStream({
    required String currentUserId,
    required String otherUserId,
  });
  Future<Map<String, bool>> isBlocked({required String currentUserId, required String otherUserId,
  });
  Future<void> clearMessages({
    required String currentUserId,
    required String chatId,
  });
  Future<List<UserModel>>getBlockedUsers({required String currentUserId}) ;
  }
