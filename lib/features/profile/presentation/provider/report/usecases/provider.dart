import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../auth/presentation/providers/repsoitory/auth_api_reposiory_provider.dart';
import '../../../../../user/presentation/provider/repository/repository_provider.dart';
import '../../../../domain/usecase/report/get_my_report_usecase.dart';
import '../../../../domain/usecase/report/report_use_usecase.dart';
import '../repository/provider.dart';

final reportUserUseCaseProvider = Provider<ReportUserUseCase>((ref) {
  final repository = ref.read(reportRepositoryProvider);
  final auth = ref.read(authUserRepositoryProvider);

  return ReportUserUseCase(repository,auth);
});

final getMyReportsUseCaseProvider = Provider<GetMyReportsUseCase>((ref) {
  final repository = ref.read(reportRepositoryProvider);
  final auth = ref.read(authUserRepositoryProvider);

  return GetMyReportsUseCase(repository,auth);
});
