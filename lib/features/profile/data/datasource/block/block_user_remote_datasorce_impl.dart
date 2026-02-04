import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../../../user/data/user_model/user_model.dart';
import '../../model/block/block_privacy_model.dart';
import 'block_user_remote_datasorce.dart';

class BlockDataSourceImpl implements BlockDataSource {
  final FirebaseFirestore firestore;
  BlockDataSourceImpl(this.firestore);


  @override
  Future<String> blockUser({required String currentUserId,required String blockedUserId,

  })
  async {
    final String blockedId = const Uuid().v4();

    final userDoc = firestore.collection('users').doc(currentUserId);

    final docRef = firestore
        .collection('users')
        .doc(currentUserId)
        .collection('blocked_users')
        .doc(blockedId); // معرف تلقائي
    final blockModel = BlockModel(
      blockId: blockedId,
      blockedUserId: blockedUserId,
      blockedAt: DateTime.now(),
    );
    await docRef.set(blockModel.toMap());

    await userDoc.update({
      'blockedUsers': FieldValue.arrayUnion([blockedUserId]),
      'isBlocked': true,
    });
    return blockedId;
  }


  @override
  Future<void> unblockUser({
    required String currentUserId,
    required String blockedUserId,
    String? blockedId,
  }) async {
    final userDocRef = firestore.collection('users').doc(currentUserId);
    final blockedUsersCol = userDocRef.collection('blocked_users');

    if (blockedId != null && blockedId.isNotEmpty) {
      await blockedUsersCol.doc(blockedId).delete();
    } else {
      final query = await blockedUsersCol
          .where('blockedUserId', isEqualTo: blockedUserId)
          .limit(1)
          .get();
      for (final doc in query.docs) {
        await doc.reference.delete();
      }
    }

    await userDocRef.update({
      'blockedUsers': FieldValue.arrayRemove([blockedUserId]),
      'isBlocked': false,
    });
  }

  Future<Map<String, bool>> isBlocked({required String currentUserId, required String otherUserId}) async {
    final myBlockSnapshot = await firestore
        .collection('users')
        .doc(currentUserId)
        .collection('blocked_users')
        .where('blockedUserId', isEqualTo: otherUserId)
        .limit(1)
        .get();

    final otherBlockSnapshot = await firestore
        .collection('users')
        .doc(otherUserId)
        .collection('blocked_users')
        .where('blockedUserId', isEqualTo: currentUserId)
        .limit(1)
        .get();

    return {
      'iBlocked': myBlockSnapshot.docs.isNotEmpty,
      'heBlocked': otherBlockSnapshot.docs.isNotEmpty,
    };
  }

  @override
  Stream<bool> isBlockedMeStream({
    required String currentUserId,
    required String otherUserId,
  }) {
    return firestore
        .collection('users')
        .doc(currentUserId)
        .collection('blocked_users')
        .where('blockedUserId', isEqualTo: otherUserId)
        .snapshots()
        .map((snap) => snap.docs.isNotEmpty);
  }



  @override
  Future<void> clearMessages({
    required String chatId,
    required String currentUserId,
  }) async {
    try {
      final messagesRef = firestore
      .collection('users').doc(currentUserId)
          .collection('chats')      // الوصول لمكان الـ chat الأساسي
          .doc(chatId)
          .collection('messages');

      final snapshots = await messagesRef.get();
      for (var doc in snapshots.docs) {
        await doc.reference.delete();
      }


    } catch (e) {
      print('❌ Error clearing messages: $e');
      throw Exception('Failed to clear messages for chatId: $chatId');
    }
  }
  @override

  Future<List<UserModel>> getBlockedUsers({required String currentUserId}) async {
    try {
      final blockedUsers = <UserModel>[];

      final blockedUsersSnapshot = await firestore
          .collection('users')
          .doc(currentUserId)
          .collection('blocked_users')
          .get();

      for (var doc in blockedUsersSnapshot.docs) {
        final blockModel = BlockModel.fromMap(doc.data(), doc.id);

        final userDoc = await firestore.collection('users').doc(blockModel.blockedUserId).get();
        if (userDoc.exists && userDoc.data() != null) {
          blockedUsers.add(UserModel.fromMap(userDoc.data()!));
        }
      }

      return blockedUsers;
    } catch (e, stackTrace) {
      print('Error fetching blocked users: $e');
      print(stackTrace);
      // إعادة قائمة فارغة أو رفع استثناء حسب الحاجة
      return [];
    }
  }

}
