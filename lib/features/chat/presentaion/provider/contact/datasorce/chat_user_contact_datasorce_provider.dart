import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/datasorce/contact/user/chat_user_contact_remote_datasource.dart';



final chatUserContactRemoteDataSourceProvider = Provider<ChatUserContactRemoteDataSource>((ref) {
  return ChatUserContactRemoteDataSource(
    fire: FirebaseFirestore.instance,
  );
});


