import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../state/report/report_state.dart';
import '../../../viewmodel/report/report_viewmodel.dart';
import '../usecases/provider.dart';

final reportViewModelProvider = StateNotifierProvider<ReportViewModel, ReportState>((ref) {
  final reportUserUseCase = ref.watch(reportUserUseCaseProvider);
  final GetMyReportsUseCase=ref.watch(getMyReportsUseCaseProvider);
  return ReportViewModel(reportUserUseCase: reportUserUseCase,
      getMyReportsUseCase: GetMyReportsUseCase);
});


