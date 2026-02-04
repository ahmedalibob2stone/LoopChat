import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/ datasources/auth_api_datasorce.dart';
import '../../../data/ repositories/auth_api_repository_impl.dart';
import '../../../domain/repositories/auth_api_repository.dart';
import '../../../domain/usecase/verify_otp_usecase.dart';
import '../repsoitory/auth_user_repository_provider.dart';



final verifyOtpUseCaseProvider = Provider<VerifyOtpUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return VerifyOtpUseCase(repository);
});