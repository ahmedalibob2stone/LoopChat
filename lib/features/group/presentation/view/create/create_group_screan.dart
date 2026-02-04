import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:loopchat/core/utilities/snackbar/app_snackbar.dart';
import 'package:loopchat/features/group/presentation/view/create/widgets/contact%20count/contact_count_widget.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../provider/viewmodel/create/create_group_viewmodel_provider.dart';
import '../../state/create/create_group_state.dart';
import '../contacts_screan.dart';


class CreateGroupScreen extends ConsumerStatefulWidget {
  const CreateGroupScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends ConsumerState<CreateGroupScreen> {
  final TextEditingController groupController = TextEditingController();


  @override
  void initState() {
    super.initState();


  }

  void createGroup() async {
    final name = groupController.text.trim();
    await ref.read(CreateGroupViewModelProvider.notifier).createGroup(name);
    Navigator.pop(context,true);

  }
  Future<void> _pickImage() async {
    await ref.read(CreateGroupViewModelProvider.notifier).pickGroupImage();

  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final double titleFontSize = screenWidth * 0.045;
    final double iconSize = screenWidth * 0.07;
    final double avatarRadiusContact = screenWidth * 0.07;
    final double padding = screenWidth * 0.02;
    final groupState = ref.watch(CreateGroupViewModelProvider);
    final double avatarRadius = MediaQuery.of(context).size.width * 0.19;

    ref.listen<GroupState>(CreateGroupViewModelProvider, (previous, next) {
      if (next.isError != null && next.isError!.isNotEmpty ) {
        AppSnackbar.showError(context, next.isError!);}


      else if (next.isSuccess && next.message != null) {
        AppSnackbar.showSuccess(context, next.message!);
        Future.delayed(const Duration(milliseconds: 500), () {
          if (!mounted) return;
          Navigator.pop(context,true);
        });

      }

      else if (next.isLoading && next.message != null) {
        AppSnackbar.showSuccess(context, next.message!);
      }
    });
    return Scaffold(
      appBar: AppBar(
        backgroundColor:AppColors.kkPrimaryColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(

          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create Group',
              style: TextStyle(
                color: Colors.white,
                fontSize: MediaQuery.of(context).size.width * 0.05,
              ),
            ),
            ContactsCountWidget()
          ],
        ),

      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(19.0),
            child: Column(
              children: [
                const SizedBox(height: 20),

                Builder(
                  builder: (context) {
                    final  ImageProvider<Object>? bgImage = groupState.localImagePath != null
                        ? FileImage(File(groupState.localImagePath!))
                        : (groupState.imageUrl != null && groupState.imageUrl!.isNotEmpty
                        ? NetworkImage(groupState.imageUrl!)
                        : null);

                    return SizedBox(
                      height: avatarRadius * 2,
                      width: avatarRadius * 2,
                      child: Stack(
                        clipBehavior: Clip.none,

                        children: [
                          CircleAvatar(
                            backgroundColor: const Color(0xFFE0E0E0),

                            radius: avatarRadius,
                            backgroundImage: bgImage,
                            child: bgImage == null
                                ? const Icon(Icons.person, size: 60, color: Colors.white)
                                : null,
                          ),

                          if (groupState.isImageLoading)
                            Positioned.fill(
                              child: Container(
                                alignment: Alignment.center,
                                color: Colors.transparent, // خلفية شفافة أثناء التحميل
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
                    );
                  },
                ),

                Container(
                  margin: const EdgeInsets.only(top: 30.0),
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(0),
                  ),
                  child: TextFormField(
                    controller: groupController,
                    textInputAction: TextInputAction.done,
                    keyboardType: TextInputType.text,
                    decoration: const InputDecoration(
                      icon: Icon(Icons.group),
                      hintText: "Enter Group Name",
                      border: InputBorder.none,
                    ),
                  ),
                ),

                Container(
                  margin: const EdgeInsets.only(top: 10.0),
                  alignment: Alignment.topLeft,
                  padding: const EdgeInsets.all(8),
                  child: const Text(
                    'Select Contacts',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                ),

                const Divider(),
                SizedBox(
                  height: 300, // يمكنك تغييره حسب تصميمك

                  child: SelectContactsGroup(
                    selectedIndices: ref.watch(CreateGroupViewModelProvider).selectedContactsIndex,
                    onSelectUser: (index, user) {
                      ref.read(CreateGroupViewModelProvider.notifier).selectUser(index, user);
                    }, titleFontSize: titleFontSize,
                    padding: padding,
                    avatarRadius: avatarRadiusContact,
                    iconSize: iconSize,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(

        backgroundColor: AppColors.kkPrimaryColor,
        onPressed: groupState.isNextLoading ? null :

        createGroup,
        child: groupState.isNextLoading
            ? const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
        )

            : const Icon(Icons.done, color: Colors.white),
      ),

    );
  }

}