import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/services/firebase_storage_repository.dart';
import '../../../user/domain/entities/user_entity.dart';
import '../model/group/group.dart';


class CreateGroupRemoteDatasource {
  final FirebaseFirestore fire;
  final FirebaseStorageRepository storageRepository;


  CreateGroupRemoteDatasource({
    required this.fire,
    required this.storageRepository,
  });
  final groupId= Uuid().v1();


  Future<void> createGroup({
    required String name,
    required File profile,
    required List<UserEntity> selectedUsers, // بدل Contact
    required String currentUserUid,
    required String currentUserCountry,
  }) async {
    try {
      print(' بدء إنشاء الجروب...');
      print('👤 المستخدم الحالي: $currentUserUid');

      final uids = selectedUsers.map((user) => user.uid).toList();

      final allUids = [currentUserUid, ...uids];

      Map<String, int> unreadMessageCount = {
        for (var uid in allUids) uid: 0,
      };

      final profileUrl = await storageRepository.storeFiletofirstorage(
        'group/$groupId',
        profile,
      );

      final groupModel = GroupModel(
        groupId: groupId,
        ownerUid: currentUserUid,
        adminUids: [currentUserUid],
        membersUid: allUids,
        name: name,
        groupPic: profileUrl,
        lastMessage: '',
        timeSent: DateTime
            .now()
            .millisecondsSinceEpoch,
        unreadMessageCount: unreadMessageCount,
        archivedUsers: [],
      );

      await fire.collection('groups').doc(groupId).set(groupModel.toMap());

      print('🎉 تم إنشاء الجروب بنجاح: ${groupModel.membersUid}');
    } catch (e, st) {
      print('❌ خطأ أثناء إنشاء الجروب: $e');
      print(st);
    }
  }


  Future<String> addPofileGroupe(File file) async {
    String profileUrl = await storageRepository.storeFiletofirstorage(
      'group/$groupId', file,
    );

    await fire.collection('groups').doc(groupId).set(
      {'groupPic': profileUrl},
      SetOptions(merge: true),
    );

    return profileUrl;
  }
}