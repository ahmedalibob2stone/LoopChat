import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../../../../../core/utilities/error/map_exception_to_massage.dart';
import '../../../../../core/utilities/network/check_internet.dart';

import '../../../domain/usecase/info/update_group_info_usecase.dart';
import '../../state/update/update_group_info_state.dart';

class UpdateGroupInfoViewModel extends StateNotifier<UpdateGroupInfoState> {
  final UpdateGroupInfoUseCase updateGroupInfoUseCase;

  // خزن كل صورة حسب groupId بدل selectedImage واحد
  final Map<String, File?> selectedImages = {};

  UpdateGroupInfoViewModel({required this.updateGroupInfoUseCase})
      : super(UpdateGroupInfoState());

  MapExceptionToMassage _mapExceptionToMassage = MapExceptionToMassage();
  CheckInternetConnection checkInternetConnection = CheckInternetConnection();

  /// فقط اختيار صورة بدون رفع
  Future<void> pickImage({required String groupId}) async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      selectedImages[groupId] = File(picked.path);
      state = state.copyWith(selectedImage: selectedImages[groupId]);
    }
  }

  /// اختيار صورة ورفعها
  Future<void> pickAndUploadImage({required String groupId}) async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final selectedImage = File(picked.path);
    selectedImages[groupId] = selectedImage;
    state = state.copyWith(selectedImage: selectedImage);

    if (!await checkInternetConnection.checkInternet()) {
      state = state.copyWith(error: "No internet connection");
      return;
    }

    state = state.copyWith(isLoading: true, error: null, isSuccess: false);

    try {
      await updateGroupInfoUseCase.execute(
        groupId: groupId,
        newName: null,
        newProfileImage: selectedImage,
      );

      state = state.copyWith(
        isLoading: false,
        isSuccess: true,
        successMessage: "Group image updated successfully",
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: "Failed to update group image",
      );
    }
  }

  /// تحديث اسم الجروب
  Future<void> updateGroupInfo({
    required String groupId,
    String? newName,
    bool isNameOnly = false,
  }) async {
    if (!await checkInternetConnection.checkInternet()) {
      state = state.copyWith(
        error: "No internet connection",
      );
      return;
    }

    if (newName == null || newName.trim().isEmpty) {
      state = state.copyWith(error: "Group name cannot be empty");
      return;
    }

    state = state.copyWith(
      isLoading: true,
      error: null,
      isSuccess: false,
    );

    try {
      await updateGroupInfoUseCase.execute(
        groupId: groupId,
        newName: newName,
        newProfileImage: null,
      );

      state = state.copyWith(
        isLoading: false,
        isSuccess: true,
        successMessage: "Group name updated successfully",
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: "Failed to update group name",
      );
    }
  }

  /// للحصول على الصورة الخاصة بجروب معين
  File? getSelectedImage(String groupId) {
    return selectedImages[groupId];
  }
}
