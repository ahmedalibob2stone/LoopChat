import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utilities/network/check_internet.dart';
import '../../core/utilities/map_verify_exception_to_massage.dart';
import '../../domain/usecase/send_otp_usecase.dart';
import '../../domain/usecase/sign_in_with_token_usecase.dart';
import '../../domain/usecase/verify_otp_usecase.dart';
import '../state/verifiy_opt_state.dart';


class VerifyOtpViewModel extends StateNotifier<VerifyOtpState> {
  final VerifyOtpUseCase _verifyOtpUseCase;
  final SignInWithTokenUseCase _signInWithTokenUseCase;
  final SendOtpUseCase _sendOtpUseCase;
  Timer? _resendTimer;

  VerifyOtpViewModel(
      this._verifyOtpUseCase,
      this._signInWithTokenUseCase,
      this._sendOtpUseCase)
      : super(const VerifyOtpState()){
    _startResendCountdown();
  }
  CheckInternetConnection checkInternetConnection=CheckInternetConnection();

  MapVerifyExceptionToMassage mapVerifyExceptionToMassage=MapVerifyExceptionToMassage();
  void _setError(String message) {
    if (state.status != VerifyOtpStatus.error || state.errorMessage != message) {
      state = state.copyWith(status: VerifyOtpStatus.error, errorMessage: message);
    }
  }


  bool _isValidOtp(String otp) => RegExp(r'^\d{6}$').hasMatch(otp);



  Future<void> verifyOtp(String phoneNumber, String otp) async {
    final connected = await checkInternetConnection.checkInternet();
    if (!connected) {
      _setError("No internet connection");
      return;
    }

    if (!_isValidOtp(otp)) {
      _setError("Invalid code format");
      return;
    }

    state = state.copyWith(status: VerifyOtpStatus.verifying, errorMessage: null);

    try {
      final result = await _verifyOtpUseCase.execute(phoneNumber, otp);

      if (result == null || result.token == null) {
        state = state.copyWith(
          status: VerifyOtpStatus.error,
          errorMessage: "Wrong verification code",
          attemptsLeft: result?.attempts ?? state.attemptsLeft,
        );
        _startResendCountdown();
      } else {
        await _signInWithTokenUseCase.execute(result.token!);

        state = state.copyWith(status: VerifyOtpStatus.verified, errorMessage: null);
      }
    } catch (e) {
      _setError(mapVerifyExceptionToMassage.mapExceptionToMessage(e));
    }
  }

  Future<void> resendOtp(String phoneNumber) async {
    if (state.attemptsLeft <= 0) {
      _setError("Maximum resend attempts reached");
      state = state.copyWith(canResendOtp: false);
      return;
    }

    final connected = await checkInternetConnection.checkInternet();;
    if (!connected) {
      _setError("No internet connection");
      return;
    }

    try {
      await _sendOtpUseCase.execute(phoneNumber);
      state = state.copyWith(attemptsLeft: state.attemptsLeft - 1);
      _startResendCountdown();
    } catch (e) {
      _setError("Failed to resend OTP");
    }
  }

  void _startResendCountdown() {
    state = state.copyWith(resendSeconds: 60, canResendOtp: false, errorMessage: null);
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.resendSeconds > 0) {
        state = state.copyWith(resendSeconds: state.resendSeconds - 1);
      } else {
        if (state.canResendOtp != true || state.errorMessage != null) {
          state = state.copyWith(canResendOtp: true, errorMessage: null);
        }
        timer.cancel();
      }
    });
  }

  void reset() {
    state = const VerifyOtpState();
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }
}
