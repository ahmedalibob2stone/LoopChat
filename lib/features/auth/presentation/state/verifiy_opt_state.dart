enum VerifyOtpStatus { initial, verifying, verified, error }

class VerifyOtpState {
  final VerifyOtpStatus status;
  final String? errorMessage;
  final int attemptsLeft;
  final bool canResendOtp;
  final int resendSeconds;

  const VerifyOtpState({
    this.status = VerifyOtpStatus.initial,
    this.errorMessage,
    this.attemptsLeft = 5,
    this.canResendOtp = false,
    this.resendSeconds = 0,
  });

  VerifyOtpState copyWith({
    VerifyOtpStatus? status,
    String? errorMessage,
    int? attemptsLeft,
    bool? canResendOtp,
    int? resendSeconds,
  }) {
    return VerifyOtpState(
      status: status ?? this.status,
      errorMessage: errorMessage,
      attemptsLeft: attemptsLeft ?? this.attemptsLeft,
      canResendOtp: canResendOtp ?? this.canResendOtp,
      resendSeconds: resendSeconds ?? this.resendSeconds,
    );
  }
}
