
import 'package:country_picker/country_picker.dart';

enum SendOtpStatus { initial, sending, sent, error }

class SendOtpState {
  final SendOtpStatus status;
  final String? errorMessage;
 final Country? selectedCountry;

  const SendOtpState({
    this.status = SendOtpStatus.initial,
    this.errorMessage,
    this.selectedCountry,
  });

  SendOtpState copyWith({
    SendOtpStatus? status,
    String? errorMessage,
    Country?selectedCountry
  }) {
    return SendOtpState(
      status: status ?? this.status,
      errorMessage: errorMessage,
      selectedCountry: selectedCountry ?? this.selectedCountry,

    );
  }
}
