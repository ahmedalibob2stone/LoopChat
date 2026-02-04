import 'package:cloud_firestore/cloud_firestore.dart';

import '../../model/singel call/singel_call_model.dart';



class SingelCallRemoteDataSource {
  final FirebaseFirestore _firestore;

  SingelCallRemoteDataSource(this._firestore);


  Future<void> createSingleCall(SingleCallModel model) async {
    await _firestore
        .collection('users')
        .doc(model.callerId)
        .collection('calls')
        .doc(model.callId)
        .set(
      model.copyWith(hasDialled: true,).toMap(),
    );

    await _firestore
        .collection('users')
        .doc(model.receiverId)
        .collection('calls')
        .doc(model.callId)
        .set(
      model.copyWith(hasDialled: false,).toMap(),
    );
  }

  Stream<SingleCallModel?> getIncomingCall(String currentUserId) {
    return _firestore
        .collection('users')
        .doc(currentUserId)
        .collection('calls')
        .where('receiverId', isEqualTo: currentUserId)
        .where('status', isEqualTo: 'ringing')
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;

      final doc = snapshot.docs.first;
      final data = doc.data();

      data['callId'] = doc.id;

      final model = SingleCallModel.fromMap(data);

      final DateTime callTime = model.timestamp;
      final DateTime now = DateTime.now();

      if (now.difference(callTime).inMinutes > 1) {
        return null;
      }

      return model;
    });
  }



  Future<void> deleteSingleCall(     String callId,
       String callerId,) async {
    await _firestore
        .collection('users')
        .doc(callerId)
        .collection('calls')
        .doc(callId)
        .delete();
  }


  Stream<List<SingleCallModel>> getAllSingleCallsStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('calls')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['callId'] = doc.id;
        return SingleCallModel.fromMap(data);
      }).toList();
    });
  }

  Future<void> cancelCall( String callId,String callerId, String receiverId,) async {


    if (callId == null) {
      print("CancelCall: callId is null!");
      return;
    }
    await _firestore.collection('users')
        .doc(callerId)
        .collection('calls')
        .doc(callId).update({'status':'ended'});

    await  _firestore.collection('users')
        .doc(receiverId)
        .collection('calls')
        .doc(callId).update({'status':'ended'});

  }

  Future<void> declineCall(String callId,String callerId, String receiverId) async {

    await   _firestore.collection('users')
        .doc(callerId)
        .collection('calls')
        .doc(callId).update({'status':'ended'});

    await  _firestore.collection('users')
        .doc(receiverId)
        .collection('calls')
        .doc(callId).update({'status':'ended'});


  }


  Future<void> acceptCall( String callId,String callerId, String receiverId) async {


  await _firestore.collection('users')
        .doc(callerId)
        .collection('calls')
       .doc(callId).update({'status':'connected'});


    await  _firestore.collection('users')
        .doc(receiverId)
        .collection('calls')
        .doc(callId).update({'status':'connected'});



  }
}
