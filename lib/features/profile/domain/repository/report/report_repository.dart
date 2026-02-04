

import '../../entities/report/report_entities.dart';

abstract class ReportRepository {
  Future<void> reportUser({
    required String reportedUserId, required String reason,
    required String reporterUserId

  });
  String? getCurrentUserId();

  Future<List<ReportEntity>> getMyReports(String reporterUserId);
}
