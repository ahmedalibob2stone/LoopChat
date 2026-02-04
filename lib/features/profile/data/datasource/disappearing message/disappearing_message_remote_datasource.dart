import 'package:cloud_firestore/cloud_firestore.dart';
import '../../model/disappearing message/disappearing_message_model.dart';

class DisappearingMessageRemoteDataSource {
  final FirebaseFirestore firestore;

  DisappearingMessageRemoteDataSource(this.firestore);

  Future<void> setDisappearingMessageSetting({
    required DisappearingMessageModel model,
    required String currentUserUid,
  }) async {
    final docRef = firestore
        .collection('users')
        .doc(currentUserUid)
        .collection('chats')
        .doc(model.chatId)
        .collection('disappearing_messages')
        .doc(model.chatId);

    await docRef.set(model.toMap(), SetOptions(merge: true));
  }

  Stream<DisappearingMessageModel?> getDisappearingMessageSettingStream({
    required String currentUserUid,
    required String chatId,
  }) {
    final docRef = firestore
        .collection('users')
        .doc(currentUserUid)
        .collection('chats')
        .doc(chatId)
        .collection('disappearing_messages')
        .doc(chatId);

    return docRef.snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        return DisappearingMessageModel.fromMap(
          Map<String, dynamic>.from(doc.data()!),
        );
      }
      return null;
    });
  }
}
