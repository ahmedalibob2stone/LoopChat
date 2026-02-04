import '../../../auth/domain/repositories/auth_user_repository.dart';
import '../repositories/status_repository.dart';
import 'dart:io';


class UploadStatusUseCase {
  final IStatusRepository repository;
  final AuthUserRepository auth;

  UploadStatusUseCase(this.repository,this.auth);

  Future<void> call({
    required String username,
    required String profilePic,
    required String phoneNumber,
    required File statusImage,
    required String statusMessage,
    required Map<String, List<String>> seenBy,


  }) async {
    final currentUserId = auth.getCurrentUserId();
    if (currentUserId == null) {
      throw Exception('User not logged in');
    }


    await repository.uploadStatus(
      username: username,
      profilePic: profilePic,
      phoneNumber: phoneNumber,
      statusImage: statusImage,
      statusMessage: statusMessage,
      seenBy: {}, uid: currentUserId,
    );
  }
}
