import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/core/utilities/snackbar/app_snackbar.dart';

import '../../../../../core/widgets/button container/Buttom_container.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/routes/page_routes.dart';
import '../../provider/vm/add/add_user_info_view_model.dart';

class AddUserInfoScrean extends ConsumerStatefulWidget {
  const AddUserInfoScrean({Key? key}) : super(key: key);

  @override
  ConsumerState<AddUserInfoScrean> createState() => _AddUserInfoScreanState();
}

class _AddUserInfoScreanState extends ConsumerState<AddUserInfoScrean> {

  final _nameController = TextEditingController();
  final _statusController = TextEditingController();
  @override
  void initState() {
    super.initState();

  }

  @override
  void dispose() {
    _nameController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    await ref.read(UserInfoViewModelProvider.notifier).pickImage();

  }


  Future<void> _updateName() async {

    await ref.read(UserInfoViewModelProvider.notifier).addName(_nameController.text.trim());
  }

  Future<void> _updateStatus() async {

    await ref.read(UserInfoViewModelProvider.notifier).addStatus(_statusController.text.trim());

  }

  Future<void> _handleNext() async {

    await ref.read(UserInfoViewModelProvider.notifier).
    handleNext(_nameController.text.trim(),_statusController.text);
    {
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          PageRouter.MobileScreenLayout,
              (route) => false,
        );
      }
    }

  }

  @override
  Widget build(BuildContext context) {
    ref.listen(UserInfoViewModelProvider, (previous, next) {
      if (next.nameError != null) {
        AppSnackbar.showError(context, next.nameError!);
      } else if (next.statusError != null) {
        AppSnackbar.showError(context, next.statusError!);
      } else if (next.imageError != null) {
        AppSnackbar.showError(context, next.imageError!);
      }
      if (previous?.user == null && next.user != null) {
        _nameController.text = next.user!.name ?? '';
        _statusController.text = next.user!.statu ?? '';
      }
    });

    final screenWidth = MediaQuery.of(context).size.width;


    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        automaticallyImplyLeading: true,
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final profileState = ref.watch(UserInfoViewModelProvider);
          final Vm = ref.read(UserInfoViewModelProvider.notifier);

          final double avatarRadius = MediaQuery.of(context).size.width * 0.15;

          final ImageProvider? bgImage = Vm.pickedImage != null
              ? FileImage(File(Vm.pickedImage!.path))
              : (profileState.user?.profile != null && profileState.user!.profile!.isNotEmpty
              ? NetworkImage(profileState.user!.profile!)
              : null);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
              SizedBox(
              height: avatarRadius * 2,
              width: avatarRadius * 2,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: avatarRadius,
                    backgroundColor: Colors.grey[300],
                    backgroundImage: bgImage as ImageProvider<Object>?,
                    child: bgImage == null
                        ? const Icon(Icons.person, size: 60, color: Colors.white)
                        : null,
                  ),

                  if (profileState.isImageLoading)
                    Positioned.fill(
                      child: Container(
                        alignment: Alignment.center,
                        child: const SizedBox(
                          height: 36,
                          width: 36,
                          child: CircularProgressIndicator(strokeWidth: 3),
                        ),
                      ),
                    ),

                  Positioned(
                    right: 0,
                    bottom: 5,
                    child: InkWell(
                      onTap: _pickImage,
                      child: const CircleAvatar(
                        radius: 17,
                        backgroundColor: AppColors.kkPrimaryColor,
                        child: Icon(Icons.add_a_photo, color: Colors.white, size: 19),
                      ),
                    ),
                  ),
                ],
              ),
            ),
                const SizedBox(height: 30),

                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Name',
                          border: UnderlineInputBorder(),
                        ),
                      ),
                    ),
                    profileState.isSavingName
                        ? const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : IconButton(
                      icon: const Icon(Icons.edit, color: AppColors.kkPrimaryColor),
                      onPressed: _updateName,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _statusController,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          border: UnderlineInputBorder(),
                        ),
                      ),
                    ),
                    profileState.isSavingStatus
                        ? const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : IconButton(
                      icon: const Icon(Icons.edit, color: AppColors.kkPrimaryColor),
                      onPressed: _updateStatus,
                    ),
                  ],
                ),
                const SizedBox(height: 100),
                SizedBox(height: MediaQuery.of(context).size.height * 0.05),
          profileState.isNextLoading
          ? const Center(child: CircularProgressIndicator())
              : ButtonContainerWidget(
          color: AppColors.kkPrimaryColor,
          text: 'Next',
          onTapListener: _handleNext
          )

          ],

          )
          );




        },
      )
    );
  }
}
