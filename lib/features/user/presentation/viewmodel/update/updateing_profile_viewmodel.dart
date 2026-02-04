import 'dart:async';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/utilities/error/map_exception_to_massage.dart';
import '../../../../../core/utilities/network/check_internet.dart';
import '../../../domain/entities/user_entity.dart';
import '../../../domain/usecases/get_my_data_stream_usecase.dart';

import '../../../domain/usecases/update_uer_profile_picture_usecase.dart';
import '../../../domain/usecases/update_uer_status_usecase.dart';
import '../../../domain/usecases/update_user_name_usercase.dart';
import '../../state/add/user_info_state.dart';




class UpdateProfileViewModel extends StateNotifier<UserInfoState> {
  final UpdateProfileImageUseCase _updateProfileImageUseCase;
  final UpdateUserStatusUseCase _updateUserStatusUseCase;
  final UpdateUserNameUseCase _updateUserNameUseCase;
  final GetMyDataStreamUseCase _getMyDataStreamUseCase;
  StreamSubscription<UserEntity?>? _userStreamSubscription;


  UpdateProfileViewModel({
    required UpdateProfileImageUseCase updateProfileImageUseCase,
    required UpdateUserStatusUseCase updateUserStatusUseCase,
    required UpdateUserNameUseCase updateUserNameUseCase,
    required GetMyDataStreamUseCase getMyDataStreamUseCase,
  })  : _updateProfileImageUseCase = updateProfileImageUseCase,
        _updateUserStatusUseCase = updateUserStatusUseCase,
        _updateUserNameUseCase = updateUserNameUseCase,
        _getMyDataStreamUseCase = getMyDataStreamUseCase,
        super(const UserInfoState()) {
    listenToUserStream();
  }

  void clearSuccessMessage() {
    state = state.copyWith(successFullMassage: null);
  }

  MapExceptionToMassage _mapExceptionToMassage=MapExceptionToMassage();
  CheckInternetConnection checkInternetConnection=CheckInternetConnection();
  XFile? pickedImage;
  Future<void> updateProfileImage(dynamic file) async {
    final connected = await checkInternetConnection.checkInternet();
    if (!await connected) {
      state = state.copyWith(
        nameError: "Network error: please check your connection",
        isLoading: false,
      );      return;
    }

    File? imageFile;
    if (file is XFile) imageFile = File(file.path);
    if (file is! File && file is! XFile) {
      state = state.copyWith(imageError: "Invalid file type");
      return;
    }

    state = state.copyWith(isImageLoading: true, imageError: null);
    try {
      await _updateProfileImageUseCase(imageFile!);
    } catch (e) {
      state = state.copyWith(nameError: _mapExceptionToMassage.mapExceptionToMessage(e));
    } finally {
      state = state.copyWith(isImageLoading: false);
    }
  }



  Future<void> updateName(String name) async {
    final connected = await checkInternetConnection.checkInternet();
    if (!await connected) {
      state = state.copyWith(
        nameError: "Network error: please check your connection",
        isLoading: false,
      );      return;
    }

    state = state.copyWith(isLoading: true, nameError: null,isSavingName: true,
      );
    try {

      await _updateUserNameUseCase(name);
      state = state.copyWith(isLoading: false,
          successFullMassage: 'update successful name',
          isSavingName: false);

    } catch (e) {
    state = state.copyWith(nameError: _mapExceptionToMassage.mapExceptionToMessage(e)
    );
    } finally {
    state = state.copyWith(isLoading: false,
    );
    }
  }
  Future<void> updateStatus(String status) async {
    final connected = await checkInternetConnection.checkInternet();
    if (!await connected) {
      state = state.copyWith(
        nameError: "Network error: please check your connection",
        isLoading: false,
      );

      return;
    }

    state = state.copyWith(isLoading: true, statusError: null,isSavingStatus: true);
    try {
      await _updateUserStatusUseCase(status);
      state = state.copyWith(isLoading: false,
          successFullMassage: 'update successful status',isSavingStatus: false);

    } catch (e) {
      state = state.copyWith(
          nameError: _mapExceptionToMassage.mapExceptionToMessage(e));
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
  void listenToUserStream() {
    _userStreamSubscription?.cancel();

    _userStreamSubscription = _getMyDataStreamUseCase().listen(
          (userEntity) {
        state = state.copyWith(
          user: userEntity,
           isLoading:false,
        );
      },
      onError: (e) {
        state = state.copyWith(
          isLoading:false
        );
      },
    );
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      pickedImage = picked;
      try {
        updateProfileImage(picked);
      } catch (e) {
        state = state.copyWith(nameError:_mapExceptionToMassage.mapExceptionToMessage(e));

      }
    }
  }



  @override
  void dispose() {
    _userStreamSubscription?.cancel();
    super.dispose();
  }
}
