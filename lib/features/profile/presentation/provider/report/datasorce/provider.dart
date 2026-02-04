import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/datasource/report/report_remote_datasource.dart';
import '../../../../data/repository/report/report_repository_impl.dart';
import '../../../../domain/repository/report/report_repository.dart';


final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});
final reportRemoteDataSourceProvider = Provider<ReportRemoteDataSource>((ref) {
  return ReportRemoteDataSource(ref.read(firestoreProvider));
});

