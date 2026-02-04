import '../entities/status_entity.dart';
import 'dart:io';

abstract class IStatusRepository {
  Future<void> uploadStatus({
    required String username,
    required String profilePic,
    required String phoneNumber,
    required File statusImage,
    required String uid,
    required String statusMessage,
    required Map<String, List<String>> seenBy,

  });

  Stream<List<StatusEntity>> getStatusStream();
  Future<void> markStatusAsSeen({
    required String statusId,
    required List<String> imageUrls,
    required String currentUserUid,
  })
;
  Future<bool> deleteStatusPhoto(String statusId, int index, List<String> photoUrls);
}