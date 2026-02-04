import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:loopchat/core/utilities/snackbar/app_snackbar.dart';
import '../../../../../../core/constants/app_colors.dart';
import '../../../../../user/presentation/provider/vm/update_profile_view_model.dart';


class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen>
    with SingleTickerProviderStateMixin {
  final _nameController = TextEditingController();
  final _statusController = TextEditingController();

  late AnimationController _animationController;
  late Animation<double> _fadeInAnimation;

  @override
  void initState() {
    super.initState();

    _animationController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeInAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();

    final user = ref.read(UpdateProfileViewModelProvider).user;
    if (user != null) {
      _nameController.text = user.name ?? '';
      _statusController.text = user.statu ?? '';
    }
  }

  @override
  void dispose() {

    _animationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    await ref.read(UpdateProfileViewModelProvider.notifier).pickImage();
  }

  Future<void> _updateName() async {
    await ref
        .read(UpdateProfileViewModelProvider.notifier)
        .updateName(_nameController.text.trim());
  }

  Future<void> _updateStatus() async {
    await ref
        .read(UpdateProfileViewModelProvider.notifier)
        .updateStatus(_statusController.text.trim());
  }

  @override
  Widget build(BuildContext context) {

    ref.listen(UpdateProfileViewModelProvider, (previous, next) {
      if (next.successFullMassage != null && next.successFullMassage != previous?.successFullMassage) {
        AppSnackbar.showSuccess(context, next.successFullMassage!);
      }

      if (next.nameError != null && next.nameError != previous?.nameError) {
        AppSnackbar.showError(context, next.nameError!);
      }

      if (next.statusError != null && next.statusError != previous?.statusError) {
        AppSnackbar.showError(context, next.statusError!);
      }

      if (next.imageError != null && next.imageError != previous?.imageError) {
        AppSnackbar.showError(context, next.imageError!);
      }

    });

    final profileState = ref.watch(UpdateProfileViewModelProvider);
    final Vm = ref.read(UpdateProfileViewModelProvider.notifier);

    final double screenWidth = MediaQuery.of(context).size.width;
    final double avatarRadius = screenWidth * 0.18;

    final ImageProvider? bgImage = Vm.pickedImage != null
        ? FileImage(File(Vm.pickedImage!.path))
        : (profileState.user?.profile != null && profileState.user!.profile!.isNotEmpty
        ? CachedNetworkImageProvider(profileState.user!.profile!)
        : null);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.white),
        ),
        automaticallyImplyLeading: true,
        backgroundColor: AppColors.kkPrimaryColor,
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: FadeTransition(
          opacity: _fadeInAnimation,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 30),

              SizedBox(
                height: avatarRadius * 2.0,
                width: avatarRadius * 2.0,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: CircleAvatar(
                        key: ValueKey(bgImage),
                        radius: avatarRadius,
                        backgroundColor: const Color(0xFFE0E0E0),
                        backgroundImage: bgImage as ImageProvider<Object>?,
                        child: bgImage == null
                            ? Icon(
                          Icons.person,
                          size: avatarRadius * 0.9,
                          color: Colors.white,
                        )
                            : null,
                      ),
                    ),

                    if (profileState.isImageLoading)
                      Positioned.fill(
                        child: Container(
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: Colors.black26,
                            shape: BoxShape.circle,
                          ),
                          child: SizedBox(
                            height: avatarRadius * 0.6,
                            width: avatarRadius * 0.6,
                            child: const CircularProgressIndicator(strokeWidth: 3),
                          ),
                        ),
                      ),

                    Positioned(
                      right: 0,
                      bottom:5,
                      child: InkWell(
                        onTap: _pickImage,
                        borderRadius: BorderRadius.circular(30),
                        child: CircleAvatar(
                          radius: avatarRadius * 0.25,
                          backgroundColor: AppColors.kkPrimaryColor,
                          child: Icon(
                            Icons.add_a_photo,
                            color: Colors.white,
                            size: avatarRadius * 0.28,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              _buildTextField(
                controller:
                _nameController,
                label: "Name",
                onUpdate: _updateName,
                isSaving: profileState.isSavingName,
              ),

              const SizedBox(height: 25),

              _buildTextField(
                controller: _statusController,
                label: "Status",
                onUpdate: _updateStatus,
                isSaving: profileState.isSavingStatus,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required VoidCallback onUpdate,
    required bool isSaving,
  }) {
    return Row(
      children: [
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: label,
                border: const UnderlineInputBorder(),
              ),
            ),
          ),
        ),
        isSaving
            ? const Padding(
          padding: EdgeInsets.all(8.0),
          child: SizedBox(
            height: 26,
            width: 26,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        )
            : ScaleTransition(
          scale: _fadeInAnimation,
          child: IconButton(
            icon: const Icon(Icons.edit, color: AppColors.kkPrimaryColor),
            onPressed: onUpdate,
          ),
        ),
      ],
    );
  }
}
