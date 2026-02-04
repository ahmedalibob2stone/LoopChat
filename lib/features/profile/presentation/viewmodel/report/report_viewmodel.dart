import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/utilities/error/map_exception_to_massage.dart';
import '../../../../../core/utilities/network/check_internet.dart';
import '../../../domain/usecase/report/get_my_report_usecase.dart';
import '../../../domain/usecase/report/report_use_usecase.dart';
import '../../state/report/report_state.dart';


class ReportViewModel extends StateNotifier<ReportState> {
  final ReportUserUseCase reportUserUseCase;
  final GetMyReportsUseCase getMyReportsUseCase;

  ReportViewModel({
    required this.reportUserUseCase,
    required this.getMyReportsUseCase,
  }) : super(ReportState());
  MapExceptionToMassage _mapExceptionToMassage=MapExceptionToMassage();

  CheckInternetConnection checkInternetConnection=CheckInternetConnection();
  Future<void> reportUser({
    required String reportedUserId,
    required String reason,
  }) async {
    if (!await checkInternetConnection.checkInternet()) {
      state = state.copyWith(
        errorMessage: "Network error: please check your connection",
        isLoading: false,
      );
      return;
    }

    try {
      state = state.copyWith(isLoading: true, errorMessage: null, successMessage: null);

      await reportUserUseCase.call(
        reportedUserId: reportedUserId,
        reason: reason,
      );

      state = state.copyWith(
        isLoading: false,
        successMessage: 'The report has been sent successfully',
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        successMessage: null,
        errorMessage: _mapExceptionToMassage.mapExceptionToMessage(e),
      );
    }
  }

  Future<void> getMyReports() async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null, successMessage: null);

      final reports = await getMyReportsUseCase.call();

      state = state.copyWith(
        isLoading: false,
        reports: reports,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _mapExceptionToMassage.mapExceptionToMessage(e),
      );
    }
  }

  void clearMessages() {
    state = state.copyWith(errorMessage: null, successMessage: null);
  }
}
