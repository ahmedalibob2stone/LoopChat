import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../../../../../../core/constants/app_colors.dart';
import '../../../../../../../core/routes/page_routes.dart';
import '../../../../../../../core/widgets/container/from_container.dart';
import '../../../../provider/account/delet account/vm/provider.dart';

class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  String? selectedCountryCode = '+20'; // Example: Egypt
  final phoneController = TextEditingController();
  Country? selectedCountry;

  void selectCountry() {
    showCountryPicker(
      context: context,
      onSelect: (Country country) {
        setState(() {
          selectedCountry = country;
        });
      },
    );
  }

  String countryFlag(String countryCode) {
    return countryCode.toUpperCase().replaceAllMapped(
      RegExp(r'[A-Z]'),
          (match) => String.fromCharCode(match.group(0)!.codeUnitAt(0) + 127397),
    );
  }

  final countries = [
    {'name': 'Egypt', 'code': '+20'},
    {'name': 'KSA', 'code': '+966'},
    {'name': 'UEA', 'code': '+971'},
  ];

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  Future<void> onDeleteAccount() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    final hasInternet = connectivityResult != ConnectivityResult.none;

    if (!hasInternet) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No internet connection. Please check your connection.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final phone = phoneController.text.trim();
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your phone number')),
      );
      return;
    }

    final fullPhone = '${selectedCountryCode!}$phone';

    await ref.read(deleteAccountViewModelProvider.notifier).deleteAccount(fullPhone);

    final state = ref.read(deleteAccountViewModelProvider);
    if (state.isLoading) {
      return;
    } else if (state.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.errorMessage!),
          backgroundColor: Colors.red,
        ),
      );
    } else if (state.isDeleted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account deleted successfully'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pushNamedAndRemoveUntil(
        PageRouter.LoginScrean,
            (Route<dynamic> route) => false,
      );
    }
  }

  void onChangeNumber() {
    Navigator.pushNamed(context, PageRouter.ChangeNumberInfoScreen);
  }

  @override
  Widget build(BuildContext context) {
    final deleteState = ref.watch(deleteAccountViewModelProvider);

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text('Delete this account', style: TextStyle(color: Colors.white)),
            backgroundColor: AppColors.kkPrimaryColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.warning_amber_rounded, color: Colors.red),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Warning! When deleting the account:',
                        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                const Text('• This account will be deleted from Whats and all of your devices.', style: TextStyle(fontSize: 14)),
                const Text('• Your chat history will be deleted.', style: TextStyle(fontSize: 14)),
                const Text('• You will be removed from all groups.', style: TextStyle(fontSize: 14)),
                const Text('• Any channels you created will be deleted.', style: TextStyle(fontSize: 14)),
                const SizedBox(height: 16),

                const Divider(thickness: 1, color: Colors.grey),
                const SizedBox(height: 8),

                GestureDetector(
                  onTap: onChangeNumber,
                  child: Row(
                    children: [
                      const Icon(Icons.phone_android, color: Colors.grey),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Would you like to change your number instead?',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onChangeNumber,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Change Number', style: TextStyle(fontSize: 16)),
                  ),
                ),

                const SizedBox(height: 16),
                const Divider(thickness: 1, color: Colors.grey),
                const SizedBox(height: 16),

                const Text(
                  'To delete your account, please confirm your country code and phone number:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),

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
                            if (selectedCountry != null)
                              Text(
                                '${countryFlag(selectedCountry!.countryCode)} +${selectedCountry!.phoneCode}',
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
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onDeleteAccount,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Delete Account', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),

        if (deleteState.isLoading)
          Container(
            color: Colors.black45,
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          ),
      ],
    );
  }
}
