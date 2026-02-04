import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/repository/report/report_repository_impl.dart';
import '../../../../domain/repository/report/report_repository.dart';
import '../datasorce/provider.dart';

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  final remoteDataSource = ref.read(reportRemoteDataSourceProvider);
  return ReportRepositoryImpl(remoteDataSource: remoteDataSource);
});
