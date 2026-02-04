import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/button container/Buttom_container.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/page_routes.dart';
import '../../../../core/utilities/snackbar/app_snackbar.dart';
import '../../../../core/widgets/container/from_container.dart';
import '../providers/viewmodel/send_opt_vm.dart';
import '../state/send_opt_state.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController phoneController = TextEditingController();
  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  void selectCountry() {
    return ref.read(sendOtpViewModelProvider.notifier).selectCountry(context);

  }

  String countryFlag(String countryCode) {
   return ref.read(sendOtpViewModelProvider.notifier).selectCountryFlag(countryCode);

  }

  void sendOtp() {

    ref.read(sendOtpViewModelProvider.notifier).sendOtp(phoneController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sendOtpViewModelProvider);
    final Sendvm= ref.read(sendOtpViewModelProvider.notifier);

    ref.listen<SendOtpState>(sendOtpViewModelProvider, (previous, next) {
      if (next.status == SendOtpStatus.error && next.errorMessage != null) {
        if (previous?.errorMessage != next.errorMessage) {
          AppSnackbar.showError(context, next.errorMessage!);
        }
      }

      if (next.status == SendOtpStatus.sent) {
        Future.delayed(const Duration(milliseconds: 300), () {
          Navigator.pushNamed(
            context,
            PageRouter.otp_screan,
            arguments: {
              'phoneNumber': '+${Sendvm.phoneCode}${phoneController.text.trim()}',
              'isFromAddAccount': false,
            },
          );
        });
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: MediaQuery.of(context).size.height * 0.05),
              Center(
                child: Text(
                  "Enter your phone number",
                  style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width * 0.06,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.04),
              Text(
                "ChatLope will need to verify your phone number",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: MediaQuery.of(context).size.width * 0.04,
                ),
              ),
              SizedBox(height: MediaQuery.of(context).size.height * 0.04),
              Row(
                children: [
                  InkWell(
                    onTap: selectCountry,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          if (Sendvm.selectedcountry)
                            Text(
                              '${countryFlag(Sendvm.countryCode)} +${Sendvm.countryCode}',
                              style: const TextStyle(fontSize: 16),
                            )
                          else
                            const Icon(Icons.arrow_drop_down, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FormContainerWidget(
                      controller: phoneController,
                      hintText: 'Phone number',
                      inputType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 50),
              SizedBox(height: MediaQuery.of(context).size.height * 0.05),
              state.status == SendOtpStatus.sending
                  ? const Center(child: CircularProgressIndicator())
                  : ButtonContainerWidget(
                color:AppColors.kkPrimaryColor,
                text: 'Next',
                onTapListener: sendOtp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
