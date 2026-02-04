import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/services/firebase_storage_repository.dart';
import '../model/group/group.dart';

class GroupInfoRemoteDataSource {
  final FirebaseFirestore fire;
  final FirebaseStorageRepository storageRepository;


  GroupInfoRemoteDataSource({
    required this.fire, required this.storageRepository,
  });


  Future<GroupModel> getGroupById(String groupId) async {
    final doc = await fire.collection('groups').doc(groupId).get();
    if (!doc.exists) {
      throw Exception('Group not found');
    }
    final data = doc.data()!;
    return GroupModel(
      groupId: data['groupId'],
      ownerUid: data['ownerUid'],
      adminUids: List<String>.from(data['adminUids'] ?? []),
      membersUid: List<String>.from(data['membersUid'] ?? []),
      name: data['name'] ?? '',
      groupPic: data['groupPic'] ?? '',
      lastMessage: data['lastMessage'] ?? '',
      timeSent: data['timeSent'] ?? 0,
      unreadMessageCount: Map<String, int>.from(
          data['unreadMessageCount'] ?? {}),
      archivedUsers: List<String>.from(data['archivedUsers'] ?? []),
    );
  }

  Stream<GroupModel> getGroupData(String groupId) {
    return fire
        .collection('groups')
        .doc(groupId)
        .snapshots()
        .map((event) => GroupModel.fromMap(event.data()!));
  }


  Future<void> updateGroupNameAndImage({
    required String groupId, String? newName,
    File? newProfileImage,
    required String  currentUserId,
  }) async {
    final groupDoc = await fire.collection('groups').doc(groupId).get();
    if (!groupDoc.exists) {
      throw Exception("Group not found");
    }
    final data = groupDoc.data()!;
    final ownerUid = data['ownerUid'] as String;
    final adminUids = List<String>.from(data['adminUids'] ?? []);

    if (currentUserId != ownerUid && !adminUids.contains(currentUserId)) {
      throw Exception("Only owner or admins can update group info");
    }

    Map<String, dynamic> updateData = {};

    if (newName != null && newName.trim().isNotEmpty) {
      updateData['name'] = newName.trim();
    }

    if (newProfileImage != null) {
      final profileUrl = await storageRepository.storeFiletofirstorage(
        'group/$groupId',
        newProfileImage,
      );
      updateData['groupPic'] = profileUrl;
    }

    if (updateData.isNotEmpty) {
      await fire.collection('groups').doc(groupId).update(updateData);
    }
  }
  Future<String> getAdminUid(String groupId) async {
    final doc = await fire.collection('groups').doc(groupId).get();
    if (doc.exists) {
      return doc.data()!['adminUid'] as String;
    } else {
      throw Exception('Group not found');
    }
  }

  Future<String?> getUserIdByPhone(String phoneNumber) async {
    final snapshot = await fire
        .collection('users')
        .where('phoneNumber', isEqualTo: phoneNumber)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return snapshot.docs.first['uid'];
  }

}
