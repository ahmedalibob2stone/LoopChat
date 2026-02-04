
import '../ datasources/auth_api_datasorce.dart';
import '../../domain/entities/verify_otp_entity.dart';
import '../../domain/repositories/auth_api_repository.dart';

  class AuthApiRepositoryImpl implements IAuthApiRepository {
    final AuthApiDataSource apiDataSource;

    AuthApiRepositoryImpl(this.apiDataSource, );

    @override
    Future<bool> sendOtp(String phoneNumber) {
      return apiDataSource.sendOtp(phoneNumber);
    }

    @override
    Future<VerifyOtpEntity?> verifyOtp(String phoneNumber, String otp) async {
      final response = await apiDataSource.verifyOtp(phoneNumber, otp);
      if (response == null) return null;

      return VerifyOtpEntity(
        token: response.token,
        attempts: response.attempts,
      );
    }


  }
