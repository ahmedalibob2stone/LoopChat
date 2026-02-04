import 'dart:io';
import '../../../auth/domain/repositories/auth_user_repository.dart';
import '../entities/user_entity.dart';
import '../repositories/interface_user_repository.dart';

class SaveUserDataToFirebaseUseCase {
  final IUserRepository repository;
  final AuthUserRepository auth;

  SaveUserDataToFirebaseUseCase({
    required this.repository,
    required this.auth,
  });

  Future<void> call({
    required String name,
    required File? profile,
    required String statu,
  }) async {
    final uid = auth.getCurrentUserId();
    final phone = auth.getCurrentUserPhone();

    if (uid == null) {
      throw Exception("User not logged in");
    }

    final exists = await repository.isUserExists(uid);
    if (exists) {
      print("User already exists — skipping");
      return;
    }

    String photoUrl =
        "https://upload.wikimedia.org/wikipedia/commons/5/5f/Alberto_conversi_profile_pic";

    if (profile != null) {
      photoUrl = await repository.uploadProfile(uid, profile);
    }

    final user = UserEntity(
      uid: uid,
      name: name,
      profile: photoUrl,
      isOnline: false,
      lastSeen: "",
      phoneNumber: phone ?? "",
      groupId: const [],
      statu: statu,
      blockedUsers: const [],
      isBlocked: false,
    );



    await repository.saveUser(user);

    print("User saved successfully");
  }
}