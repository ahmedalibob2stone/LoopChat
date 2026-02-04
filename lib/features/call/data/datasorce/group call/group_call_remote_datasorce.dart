

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../model/group call/group_call_model.dart';

class GroupCallRemoteDataSource{
  final FirebaseFirestore _firestore;
  GroupCallRemoteDataSource(this._firestore);

  CollectionReference get _callCollection => _firestore.collection('groups');
  Future<void> createGroupCall(GroupCallModel model) async {
    final batch = _firestore.batch();

    final groupCallDoc = _callCollection
        .doc(model.groupId)
        .collection('groups_call')
        .doc(model.callId);
    batch.set(groupCallDoc, model.toMap());

    for (final uid in model.membersUid) {
      final userCallDoc =
      _firestore.collection('users').doc(uid).collection('group_call').doc(model.callId);
      batch.set(userCallDoc, model.toMap());
    }

    await batch.commit();
  }
  Future<void> acceptGroupCall(String callId, String userId, List<String> allMembers,String GroupId) async {
    final doc =await _callCollection.doc(GroupId).collection('groups_call').doc(
        callId
    ).get();
    final data = doc.data() as Map<String, dynamic>;
    final acceptedMembers = List<String>.from(data['acceptedMembers'] ?? []);

    if (!acceptedMembers.contains(userId)) acceptedMembers.add(userId);

    Map<String, dynamic> updates = {
      'acceptedMembers': acceptedMembers,
      'declinedMembers': FieldValue.arrayRemove([userId]),
    };

    if (allMembers.every((id) => acceptedMembers.contains(id))) {
      updates['status'] = 'connected';
    }

    await _callCollection.doc(callId).update(updates);
  }

  Future<void> declineGroupCall(String callId, String userId,String GroupId) async {
    await _callCollection.doc(GroupId).collection('groups_call').doc(
        callId
    ).update({
      'declinedMembers': FieldValue.arrayUnion([userId]),
      'acceptedMembers': FieldValue.arrayRemove([userId]),
      'status': 'ended', // أو declined حسب المنطق
    });
  }


  Future<void> updateGroupCallMembers(
      String callId, {
        required List<String> acceptedMembers,
        required List<String> declinedMembers,
        required  String GroupId
      }) async {
    await _callCollection.doc(GroupId).collection('groups_call').doc(
        callId
    ).update({
      'acceptedMembers': acceptedMembers,
      'declinedMembers': declinedMembers,
    });
  }

  Future<void> updateGroupCallStatus(String callId, String status, String GroupId) async {
    await _callCollection.doc(GroupId).collection('groups_call').doc(
        callId
    ).update({'status': status});
  }

  Future<void> cancelGroupCall(String callId, String GroupId) async {
    await _callCollection.doc(GroupId).collection('groups_call').doc(
        callId
    ).update({'status': 'cancelled'});
  }
  Future<GroupCallModel?> getGroupCallById(String callId,String GroupId) async {
    final doc =     await _callCollection.doc(GroupId).collection('groups_call').doc(
        callId
    ).get();
    if (!doc.exists) return null;

    final data = doc.data() as Map<String, dynamic>;
    return GroupCallModel.fromMap(data);
  }
  Stream<GroupCallModel?> getIncomingGroupCall(String currentUserId, String GroupId) {
    return  _callCollection.doc(GroupId).collection('groups_call')
        .where('membersUid', arrayContains: currentUserId)
        .where('status', isEqualTo: 'ringing')
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;

      for (final doc in snapshot.docs) {
        final data = doc.data();
        data['callId'] = doc.id;

        final call = GroupCallModel.fromMap(data);


        if (data['callerId'] != currentUserId) {
          return call;
        }
      }

      return null;
    });
  }
  Stream<List<GroupCallModel>> getAllGroupCallsStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('group_call')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['callId'] = doc.id;
        return GroupCallModel.fromMap(data);
      }).toList();
    });
  }
  Future<void> deleteGroupCallForUser({
    required String userId,
    required String callId,
  }) async {
    try {
      final userCallDoc =
      _firestore.collection('users').doc(userId).collection('group_call').doc(callId);

      final docSnapshot = await userCallDoc.get();
      if (docSnapshot.exists) {
        await userCallDoc.delete();
      }
    } catch (e) {
      print('Error deleting call for user $userId: $e');
      rethrow;
    }
  }

}