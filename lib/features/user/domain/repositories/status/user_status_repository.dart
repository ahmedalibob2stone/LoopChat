abstract class UserStatusRepository {
  Future<void> updateUserStatus({required bool isOnline});

  Stream<bool> getUserOnlineStatusStream(String userId);
  Stream<String> getUserLastSeenStream(String userId);
}
