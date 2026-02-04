import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/services/firebase_storage_repository.dart';
import '../../../user/domain/entities/user_entity.dart';
import '../model/group/group.dart';

class ManageMembersRemoteDataSource {
  final FirebaseFirestore fire;
  final FirebaseStorageRepository storageRepository;


  ManageMembersRemoteDataSource({
    required this.fire,  required this.storageRepository,
  });
  Future<void> deleteProfileGroup(String groupId) async {
    final groupDoc = await fire.collection('groups').doc(groupId).get();

    if (!groupDoc.exists) return;

    final data = groupDoc.data();
    final String? profileUrl = data?['groupPic'] as String?;

    if (profileUrl == null || profileUrl.isEmpty) return;

    try {
      final String path = 'group/$groupId';

      await storageRepository.deleteFileFromStorage(path);

      await fire.collection('groups').doc(groupId).set(
        {'groupPic': FieldValue.delete()},
        SetOptions(merge: true),
      );
    } catch (e) {
      rethrow;
    }
  }
  Future<void> deleteGroup(String groupId,String currentUserId) async {
    try {
      final docRef = fire.collection('groups').doc(groupId);
      final docSnap = await docRef.get();

      if (!docSnap.exists) {
        throw Exception("Group not found");
      }

      final data = docSnap.data()!;
      final ownerUid = data['ownerUid'] as String;

      if (currentUserId != ownerUid) {
        throw Exception("Only the group owner can delete the group");
      }

      final messagesRef = docRef.collection('messages');
      final messagesSnap = await messagesRef.get();
      for (var msg in messagesSnap.docs) {
        await msg.reference.delete();
      }

      try {
        //  await storageRepository.deleteFileFromStorage('group/$groupId');
      } catch (_) {
        print(' No image found to delete for group $groupId');
      }

      await docRef.delete();

      print('🗑️ Group $groupId deleted completely');
    } catch (e, st) {
      print('❌ Error while deleting group: $e');
      print(st);
      rethrow;
    }
  }
  Stream<GroupModel> getGroupData(String groupId) {
    return fire
        .collection('groups')
        .doc(groupId)
        .snapshots()
        .map((event) => GroupModel.fromMap(event.data()!));
  }
  Future<void> addUsersToGroup(
      List<UserEntity> selectedUsers,
      String groupId,
      ) async {
    try {
      print(' بدء إضافة أعضاء إلى الجروب...');
      print(' groupId: $groupId');

      // التحقق من وجود الجروب
      final groupDoc = await fire.collection('groups').doc(groupId).get();
      if (!groupDoc.exists) {
        print(' الجروب غير موجود');
        throw Exception('Group not found');
      }

      List<String> uidsToAdd = [];

      for (var user in selectedUsers) {
        if (user.phoneNumber.isEmpty) continue;

        print(' فحص المستخدم: ${user.name}');
        print(' الرقم: ${user.phoneNumber}');

        final userQuery = await fire
            .collection('users')
            .where('phoneNumber', isEqualTo: user.phoneNumber)
            .get();

        if (userQuery.docs.isNotEmpty) {
          final userData = userQuery.docs.first.data();
          final uid = userData['uid'];
          uidsToAdd.add(uid);

          print(' تم العثور على مستخدم وإضافته إلى القائمة المؤقتة: $uid');
        } else {
          print(' لم يتم العثور على مستخدم بهذا الرقم في Firestore');
        }
      }

      if (uidsToAdd.isNotEmpty) {
        await fire.collection('groups').doc(groupId).update({
          'membersUid': FieldValue.arrayUnion(uidsToAdd),
        });
        print(' تمت إضافة الأعضاء بنجاح: $uidsToAdd');
      } else {
        print('⚠ لا يوجد أعضاء جدد لإضافتهم');
      }
    } catch (e, st) {
      print(' خطأ أثناء إضافة الأعضاء: $e');
      print(st);
      rethrow;
    }
  }

  Future<void> deleteMemberFromGroup(String groupId, String memberId,String CurrentUserUid) async {
    var groupDoc = await fire.collection('groups').doc(groupId).get();

    if (!groupDoc.exists) {
      throw Exception('Group not found');
    }

    final data = groupDoc.data()!;
    List<String> currentMembersUid = List<String>.from(data['membersUid'] ?? []);
    List<String> adminUids = List<String>.from(data['adminUids'] ?? []);
    String ownerUid = data['ownerUid'] ?? '';

    if (CurrentUserUid != ownerUid &&
        !adminUids.contains(CurrentUserUid)) {
      throw Exception('Only owner or admins can remove members');
    }

    if (currentMembersUid.contains(memberId)) {
      currentMembersUid.remove(memberId);

      adminUids.remove(memberId);

      await fire.collection('groups').doc(groupId).update({
        'membersUid': currentMembersUid,
        'adminUids': adminUids,
      });
    } else {
      throw Exception('Member not found in the group');
    }
  }

  Future<void> addAdmin(String groupId, String userIdToAdd,String CurrentUserUid) async {
    final groupDoc = await fire.collection('groups').doc(groupId).get();
    if (!groupDoc.exists) {
      throw Exception("Group not found");
    }

    final data = groupDoc.data()!;
    final ownerUid = data['ownerUid'];

    if (CurrentUserUid != ownerUid) {
      throw Exception("Only the group owner can add admins");
    }

    await fire.collection('groups').doc(groupId).update({
      'adminUids': FieldValue.arrayUnion([userIdToAdd]),
    });
  }

  Future<void> removeAdmin(String groupId, String userIdToRemove,String CurrentUserUid) async {
    final groupDoc = await fire.collection('groups').doc(groupId).get();
    if (!groupDoc.exists) {
      throw Exception("Group not found");
    }

    final data = groupDoc.data()!;
    final ownerUid = data['ownerUid'];

    if (CurrentUserUid != ownerUid) {
      throw Exception("Only the group owner can remove admins");
    }

    await fire.collection('groups').doc(groupId).update({
      'adminUids': FieldValue.arrayRemove([userIdToRemove]),
    });
  }

  Future<void> leaveGroup(String groupId,String currentUserId) async {
    try {
      final docRef = fire.collection('groups').doc(groupId);
      final docSnap = await docRef.get();

      if (!docSnap.exists) {
        throw Exception("Group not found");
      }

      final data = docSnap.data()!;
      final ownerUid = data['ownerUid'] as String;
      final members = List<String>.from(data['membersUid'] ?? []);
      final admins = List<String>.from(data['adminUids'] ?? []);

      // 🔹 لا يُسمح للمالك بالمغادرة
      if (currentUserId == ownerUid) {
        throw Exception("Owner cannot leave the group");
      }

      if (!members.contains(currentUserId)) {
        throw Exception("User is not a member of the group");
      }

      members.remove(currentUserId);
      admins.remove(currentUserId);

      final unreadMap = Map<String, dynamic>.from(data['unreadMessageCount'] ?? {});
      unreadMap.remove(currentUserId);

      await docRef.update({
        'membersUid': members,
        'adminUids': admins,
        'unreadMessageCount': unreadMap,
      });

      print(' User $currentUserId left the group successfully');
    } catch (e, st) {
      print(' Error in leaveGroup: $e');
      print(st);
      rethrow;
    }
  }


}
