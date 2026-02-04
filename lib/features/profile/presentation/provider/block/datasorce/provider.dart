

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/datasource/block/block_user_remote_datasorce.dart';
import '../../../../data/datasource/block/block_user_remote_datasorce_impl.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final blockDataSourceProvider = Provider<BlockDataSource>((ref) {
  final firestore = ref.read(firestoreProvider);

  return BlockDataSourceImpl(firestore);
});