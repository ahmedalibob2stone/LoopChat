
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../auth/domain/repositories/auth_user_repository.dart';
import '../../../../user/domain/repositories/interface_user_repository.dart';
import '../../repository/report/report_repository.dart';

class ReportUserUseCase {
  final ReportRepository repository;
  final AuthUserRepository authRepository;
  ReportUserUseCase(this.repository,this.authRepository);

  Future<void> call({
    required String reportedUserId,
    required String reason,

  }) async {
    final reporterUserId =authRepository.getCurrentUserId();
    if (reporterUserId == null) {
      throw Exception('User not logged in');
    }
    await repository.reportUser(
      reportedUserId: reportedUserId,
      reason: reason, reporterUserId: reporterUserId,

    );
  }
}
