
import '../../../domain/repositories/status/user_status_repository.dart';
import '../../datasources/status/user_status_remote_data_source.dart';
class UserStatusRepositoryImpl implements UserStatusRepository {
  final UserStatusRemoteDataSource remoteDataSource;

  UserStatusRepositoryImpl({required this.remoteDataSource});

  @override
  Future<void> updateUserStatus({required bool isOnline}) {
    return remoteDataSource.updateUserStatus(isOnline: isOnline);
  }

  @override
  Stream<bool> getUserOnlineStatusStream(String userId) {
    return remoteDataSource.getUserOnlineStatusStream(userId);
  }

  @override
  Stream<String> getUserLastSeenStream(String userId) {
    return remoteDataSource.getUserLastSeenStream(userId);
  }
}
