

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/datasources/status/user_status_remote_data_source.dart';
import '../../../../data/repositories/status/user_status_repository.dart';

final userstatusRemoteDataSourceProvider = Provider<UserStatusRemoteDataSource>((ref) {
  final firestore = FirebaseFirestore.instance;
  return UserStatusRemoteDataSource(firestore);
});

