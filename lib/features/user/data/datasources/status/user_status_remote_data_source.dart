import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserStatusRemoteDataSource {
  final FirebaseFirestore firestore;

  UserStatusRemoteDataSource(this.firestore);

  Future<void> updateUserStatus({
    required bool isOnline,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw Exception('User not authenticated');

    final userDoc = firestore.collection('users').doc(uid);

    if (isOnline) {
      await userDoc.update({
        'isOnline': true,
      });
    } else {
      await userDoc.update({
        'isOnline': false,
        'lastSeen': DateTime.now().toIso8601String().split('.').first,
      });
    }

  }



  Stream<bool> getUserOnlineStatusStream(String userId) {
    return firestore.collection('users').doc(userId).snapshots().map(
          (doc) => doc.data()?['isOnline'] ?? false,
    );
  }


  Stream<String> getUserLastSeenStream(String userId) {
    return firestore.collection('users').doc(userId).snapshots().map(
          (doc) => doc.data()?['lastSeen'] ?? '',
    );
  }


}
