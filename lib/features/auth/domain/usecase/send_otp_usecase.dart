  import '../repositories/auth_api_repository.dart';

  class SendOtpUseCase {
    final IAuthApiRepository authRepository;
    SendOtpUseCase(this.authRepository);
    Future<bool> execute(String phoneNumber) {
      return authRepository.sendOtp(phoneNumber);
    }
  }