import '../entities/verify_otp_entity.dart';
import '../repositories/auth_api_repository.dart';

class VerifyOtpUseCase {
  final IAuthApiRepository authRepository;
  VerifyOtpUseCase(this.authRepository);
  Future<VerifyOtpEntity?> execute(String phoneNumber, String otp) {
    return authRepository.verifyOtp(phoneNumber,otp);
  }
}
