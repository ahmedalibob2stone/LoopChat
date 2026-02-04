import 'dart:async';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/utilities/error/map_exception_to_massage.dart';
import '../../../../../core/utilities/network/check_internet.dart';
import '../../../../user/domain/entities/user_entity.dart';
import '../../../domain/usecase/create/add_profile_group_usecase.dart';
import '../../../domain/usecase/create/create_group_usecase.dart';
import '../../state/create/create_group_state.dart';

class CreateGroupController extends StateNotifier<GroupState> {
  final CreateGroupUseCase createGroupUseCase;
  final AddProfileGroupUsecase addProfileGroupUsecase;

  bool _isDisposed = false; // حماية ضد state بعد dispose
  final CheckInternetConnection checkInternetConnection = CheckInternetConnection();
  final MapExceptionToMassage _mapExceptionToMassage = MapExceptionToMassage();

  CreateGroupController({
    required this.createGroupUseCase,
    required this.addProfileGroupUsecase,
  }) : super(const GroupState());

  @override
  void dispose() {
    _isDisposed = true; // علم أن Controller تم التخلص منه
    super.dispose();
  }

  // حماية عند أي محاولة لتغيير state
  void _updateState(GroupState newState) {
    if (_isDisposed) return;
    state = newState;
  }

  // إدارة اختيار المستخدمين
  void selectUser(int index, UserEntity user) {
    final updatedIndexes = Set<int>.from(state.selectedContactsIndex);
    final updatedUsers = List<UserEntity>.from(state.selectedContacts);

    if (updatedIndexes.contains(index)) {
      updatedIndexes.remove(index);
      updatedUsers.remove(user);
    } else {
      updatedIndexes.add(index);
      updatedUsers.add(user);
    }

    _updateState(
      state.copyWith(
        selectedContactsIndex: updatedIndexes,
        selectedContacts: updatedUsers,
        isError: null,
        message: null,
      ),
    );
  }

  // إنشاء الجروب
  Future<void> createGroup(String name) async {
    _updateState(state.copyWith(isLoading: true, isError: null, message: null));

    if (name.isEmpty) {
      _updateState(state.copyWith(
        isError: "Please enter a group name",
        isLoading: false,
      ));
      return;
    }

    if (state.selectedContacts.isEmpty) {
      _updateState(state.copyWith(
        isError: "Please select at least one contact",
        isLoading: false,
      ));
      return;
    }

    if (state.localImagePath == null) {
      _updateState(state.copyWith(
        isError: "Please pick a group image",
        isLoading: false,
      ));
      return;
    }

    if (!await checkInternetConnection.checkInternet()) {
      _updateState(state.copyWith(
        isError: "Network error: please check your connection",
        isLoading: false,
      ));
      return;
    }

    try {
      _updateState(state.copyWith(isNextLoading: true, isError: null, message: null));

      // تأكد أن الصورة موجودة
      final profileFile = File(state.localImagePath!);

      await createGroupUseCase.execute(
        name: name,
        profile: profileFile,
        selectedContacts: state.selectedContacts,
      );

      _updateState(state.copyWith(
        isLoading: false,
        isNextLoading: false,
        isSuccess: true,
        message: "Group created successfully",
      ));
    } catch (e) {
      _updateState(state.copyWith(
        isLoading: false,
        isNextLoading: false,
        isSuccess: false,
        isError: e.toString(),
      ));
    }
  }

  // اختيار صورة الجروب
  Future<void> pickGroupImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      await addProfileGroup(picked);
    }
  }

  // إضافة صورة للجروب
  Future<String?> addProfileGroup(dynamic file) async {
    late final File imageFile;

    if (file is XFile) {
      imageFile = File(file.path);
    } else if (file is File) {
      imageFile = file;
    } else {
      _updateState(state.copyWith(imageError: "Invalid file type"));
      return null;
    }

    _updateState(state.copyWith(
      isImageLoading: true,
      imageError: null,
      localImagePath: imageFile.path,
    ));

    if (!await checkInternetConnection.checkInternet()) {
      _updateState(state.copyWith(
        isError: "Network error: please check your connection",
        isImageLoading: false,
      ));
      return '';
    }

    try {
      _updateState(state.copyWith(isImageLoading: true, imageError: null));

      final imageUrl = await addProfileGroupUsecase.execute(file: imageFile);

      _updateState(state.copyWith(
        imageUrl: imageUrl,
        isImageLoading: false,
        isSuccess: true,
      ));

      return imageUrl;
    } catch (e) {
      _updateState(state.copyWith(
        isImageLoading: false,
        imageError: _mapExceptionToMassage.mapExceptionToMessage(e),
      ));
      return null;
    } finally {
      _updateState(state.copyWith(isImageLoading: false));
    }
  }

  // إعادة تعيين التحديدات (يمكن استدعاؤه عند فتح الشاشة فقط)
  void resetSelection() {
    _updateState(state.copyWith(
      selectedContacts: [],
      selectedContactsIndex: {},
      imageUrl: null,
      isSuccess: false,
      isError: null,
      message: null,
    ));
  }
}
