

import 'package:firebase_auth/firebase_auth.dart';

import '../../../../auth/domain/repositories/auth_user_repository.dart';
import '../../../../user/domain/repositories/interface_user_repository.dart';
import '../../entities/report/report_entities.dart';
import '../../repository/report/report_repository.dart';

class GetMyReportsUseCase {
  final ReportRepository repository;
  final AuthUserRepository authRepository;

  GetMyReportsUseCase(this.repository,this.authRepository);

  Future<List<ReportEntity>> call() async {
    final reporterUserId = authRepository.getCurrentUserId();
    if (reporterUserId == null) {
      throw Exception('User not logged in');
    }
    return await repository.getMyReports(reporterUserId);
  }
}
