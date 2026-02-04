import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../data/datasorce/contact/group/chat_group_contact_remote_datasource.dart';





final chatGroupContactRemoteDatasourceProvider = Provider<ChatGroupContactRemoteDataSource>((ref) {
  return ChatGroupContactRemoteDataSource(
    fire: FirebaseFirestore.instance,
    auth: FirebaseAuth.instance,
  );
});


