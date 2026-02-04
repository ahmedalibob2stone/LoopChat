

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/datasource/disappearing message/disappearing_message_remote_datasource.dart';

final disappearingMessageDataSourceProvider = Provider<DisappearingMessageRemoteDataSource>
  ((ref) {
  return DisappearingMessageRemoteDataSource( FirebaseFirestore.instance);
});