


import 'package:firebase_auth/firebase_auth.dart';

import '../../../domain/entities/report/report_entities.dart';
import '../../../domain/repository/report/report_repository.dart';
import '../../datasource/report/report_remote_datasource.dart';

class ReportRepositoryImpl implements ReportRepository {
  final ReportRemoteDataSource remoteDataSource;

  ReportRepositoryImpl({required this.remoteDataSource});

  @override
  Future<void> reportUser({required String reportedUserId, required String reason,
    required String reporterUserId
}) async {
    return await remoteDataSource.reportUser(
      reportedUserId: reportedUserId,
      reason: reason
        ,reporterUserId:reporterUserId

    );
  }
  @override
  String? getCurrentUserId() {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  @override
  Future<List<ReportEntity>> getMyReports(String reporterUserId) async {
    final reportModels = await remoteDataSource.getMyReports(reporterUserId);
    return reportModels.map((model) => model.toEntity()).toList();
  }
}
