import 'package:country_picker/country_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utilities/network/check_internet.dart';
import '../../core/utilities/country_flag.dart';
import '../../core/utilities/map_send_exception_to_massage.dart';
import '../../domain/usecase/send_otp_usecase.dart';
import '../state/send_opt_state.dart';
class SendOtpViewModel extends StateNotifier<SendOtpState> {
  final SendOtpUseCase _sendOtpUseCase;

  SendOtpViewModel(this._sendOtpUseCase) : super(const SendOtpState());
  CheckInternetConnection checkInternetConnection=CheckInternetConnection();
  MapSendExceptionToMassage mapExceptionToMassage=MapSendExceptionToMassage();
  CountryFlag countryFlag=CountryFlag();
  Country? selectedCountry;

  Future<void> sendOtp(String phoneNumber) async {
    if (selectedCountry == null || phoneNumber.isEmpty) {
      state = state.copyWith(
          errorMessage: 'Please enter a valid phone number'
      );
      return;
    }
    if (!await checkInternetConnection.checkInternet()) {
      _setError("No internet connection. Please try again.");
      return;
    }

    state = state.copyWith(status: SendOtpStatus.sending, errorMessage: null);
    try {

      final fullPhone = '+${selectedCountry!.phoneCode}$phoneNumber';

      final success = await _sendOtpUseCase.execute(fullPhone);
      if (success) {
        state = state.copyWith(status: SendOtpStatus.sent, errorMessage: null);
      } else {

        _setError("Failed to send verification code. Please check your number.");
      }
    } catch (e) {

      state = state.copyWith(errorMessage: e.toString());
    }
  }
  void _setError(String message) {
    state = state.copyWith(status: SendOtpStatus.error, errorMessage: message);
  }

  void selectCountry(context) {
    showCountryPicker(
      context: context,
      onSelect: (Country country) {
        selectedCountry = country; // تحديث المتغير المحلي
        state = state.copyWith(selectedCountry: country); // تحديث الـ state
      },
    );
  }

  String selectCountryFlag(String countryCode){
   return countryFlag.countryFlag(countryCode);
  }
  bool get selectedcountry => state.selectedCountry != null;
  String get countryCode => state.selectedCountry!.countryCode;
  String get phoneCode => state.selectedCountry!.phoneCode;

// String get phoneNumber=>'+${selectedCountry!.phoneCode}${phoneController.text.trim()}';


}
