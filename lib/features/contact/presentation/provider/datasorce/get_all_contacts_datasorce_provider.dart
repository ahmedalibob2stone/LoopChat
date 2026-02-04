import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/datasources/contacts_remote_datasorce.dart';
import '../../../data/repositories/contacts_repository_impl.dart';
final contactDataSourceProvider = Provider<ContactsRemoteDatasorce>((ref) {
  return ContactsRemoteDatasorce(firestore: FirebaseFirestore.instance);
});

final contactRepositoryProvider = Provider<ContactRepositoryImpl>((ref) {
  final dataSource = ref.watch(contactDataSourceProvider);
  return ContactRepositoryImpl(dataSource);
});