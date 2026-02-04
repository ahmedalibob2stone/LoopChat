import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/utilities/error/map_exception_to_massage.dart';
import '../../../../../core/utilities/network/check_internet.dart';
import '../../../domain/entities/user_entity.dart';
import '../../../domain/usecases/add_user_name_usecase.dart';
import '../../../domain/usecases/add_user_profile_picture_usecase.dart';
import '../../../domain/usecases/add_user_status_usecase.dart';
import '../../../domain/usecases/get_my_data_stream_usecase.dart';
import '../../../domain/usecases/save_user_data_to_firebase_usecase.dart';
import '../../state/add/user_info_state.dart';



class AddUserInfoViewModel extends StateNotifier<UserInfoState> {
  final GetMyDataStreamUseCase _getMyDataStreamUseCase;
  final AddUserNameUseCase _addUserNameUseCase;
  final AddUserStatusUseCase _addUserStatusUseCase;
  final AddProfileImageUseCase _addProfileImageUseCase;
  final SaveUserDataToFirebaseUseCase _saveUserDataToFirebaseUseCase;

  StreamSubscription<UserEntity?>? _userSubscription;

  AddUserInfoViewModel(
      this._getMyDataStreamUseCase,
      this._addUserNameUseCase,
      this._addUserStatusUseCase,
      this._addProfileImageUseCase,
      this._saveUserDataToFirebaseUseCase,
      ) : super(const UserInfoState()) {
    _init();
  }

  void _init() {
    _userSubscription = _getMyDataStreamUseCase().listen(
          (user) {
        state = state.copyWith(user: user, isLoading: false);
      },
      onError: (e) {
        state = state.copyWith(
          nameError: "Failed to load user data",
          isLoading: false,
        );
      },
    );
  }

  MapExceptionToMassage _mapExceptionToMassage=MapExceptionToMassage();
  CheckInternetConnection checkInternetConnection=CheckInternetConnection();
  XFile? pickedImage;

  Future<void> addProfileImage(dynamic file) async {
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
      await _addProfileImageUseCase(imageFile!);
    } catch (e) {
      state = state.copyWith(nameError: _mapExceptionToMassage.mapExceptionToMessage(e));
    } finally {
      state = state.copyWith(isImageLoading: false);
    }
  }
  Future<void> addName(String name) async {
    final connected = await checkInternetConnection.checkInternet();
    if (!await connected) {
      state = state.copyWith(
        nameError: "Network error: please check your connection",
        isLoading: false,
      );      return;
    }

    state = state.copyWith(isLoading: true, nameError: null);
    try {
      await _addUserNameUseCase(name);
    } catch (e) {
      state = state.copyWith(nameError: _mapExceptionToMassage.mapExceptionToMessage(e));
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> addStatus(String status) async {
    final connected = await checkInternetConnection.checkInternet();
    if (!await connected)  {
      state = state.copyWith(
        nameError: "Network error: please check your connection",
        isLoading: false,
      );

      return;
    }

    state = state.copyWith(isLoading: true, statusError: null);
    try {
      await _addUserStatusUseCase(status);
    } catch (e) {
      state = state.copyWith(nameError: _mapExceptionToMassage.mapExceptionToMessage(e));
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }



  Future<void> saveUserData({
    required String name,
    required File? profile,
    required String statu,
  }) async {
    final connected = await checkInternetConnection.checkInternet();
    if (!await connected) {
      state = state.copyWith(
        nameError: "Network error: please check your connection",
        isNextLoading: false,
      );      return;
    }

    state = state.copyWith(isNextLoading: true);
    try {
      await _saveUserDataToFirebaseUseCase.call(
        name: name,
        profile: profile,
        statu: statu,
      );
    } catch (e) {
      state = state.copyWith(nameError:_mapExceptionToMassage.mapExceptionToMessage(e));
    } finally {
      state = state.copyWith(isNextLoading: false);
    }
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      pickedImage = picked;
      try {
        addProfileImage(picked);
      } catch (e) {
        state = state.copyWith(nameError:_mapExceptionToMassage.mapExceptionToMessage(e));

      }
    }
  }
  Future<void> adduserName(String name) async {
    state = state.copyWith(isSavingName: true);

   try{
     await addName(name);
     state = state.copyWith(isSavingName: false);

   }catch(e){
     state = state.copyWith(nameError:_mapExceptionToMassage.mapExceptionToMessage(e));

   }
  }
  Future<void> adduserStatus(String status) async {
    state = state.copyWith(isSavingStatus: true);

    try{
      await addStatus(status);
      state = state.copyWith(isSavingStatus: false);

    }catch(e){
      state = state.copyWith(nameError:_mapExceptionToMassage.mapExceptionToMessage(e));

    }
  }
  Future<void> handleNext(String name,String status) async {

    final profile = pickedImage != null ? File(pickedImage!.path) : null;


    try {
      saveUserData(name: name, profile: profile, statu: status);


    } catch (e) {
      state = state.copyWith(nameError:_mapExceptionToMassage.mapExceptionToMessage(e));
    }
  }

  @override
  void dispose() {
    _userSubscription?.cancel();

    super.dispose();
  }
}
