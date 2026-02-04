import '../../../domain/entities/report/report_entities.dart';

class ReportState {
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;
  final List<ReportEntity> reports;

  ReportState({
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
    this.reports = const [],
  });

  ReportState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
    List<ReportEntity>? reports,
  }) {
    return ReportState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      successMessage: successMessage,
      reports: reports ?? this.reports,
    );
  }
}
