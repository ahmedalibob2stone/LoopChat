import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/utilities/error/map_exception_to_massage.dart';
import '../../../../../core/utilities/network/check_internet.dart';
import '../../../domain/usecases/upload_status_usecase.dart';
import '../../state/upload/upload_status_state.dart';


class UploadStatusViewModel extends StateNotifier<UploadStatusState> {
  final UploadStatusUseCase uploadStatusUseCase;
  final currentUser;
  UploadStatusViewModel({
    required this.uploadStatusUseCase,
    required this.currentUser
  }) : super(UploadStatusState.initial());

  MapExceptionToMassage _mapExceptionToMassage=MapExceptionToMassage();
  CheckInternetConnection _checkInternetConnection=CheckInternetConnection();
  final FocusNode focusNode = FocusNode();
  final TextEditingController messageController = TextEditingController();

  Future<void> uploadStatus({
    required File file,
    required Map<String, List<String>> seenBy,
    required String statusMessage,
  }) async {
    state = const UploadStatusState(isLoading: true);

    if (!await _checkInternetConnection.checkInternet()) {
      state = state.copyWith(error: "Network error: please check your connection",
        isLoading: false,);return null;
    }
    try {
      await uploadStatusUseCase.call(
        username: currentUser.name,
        profilePic: currentUser.profile,
        phoneNumber: currentUser.phoneNumber,
        statusImage: file,
        statusMessage: statusMessage,
        seenBy: seenBy,
      );

      messageController.clear();


      state = const UploadStatusState(
          success: true,
          message:"Status uploaded successfully",
          error:null,
          isLoading: false
      );
    } catch (e) {
      state = UploadStatusState(
        isLoading: false,
        error:"error occurred while uploading the status. Please try again",
        //error:_mapExceptionToMassage.mapExceptionToMessage(e),
      );
    }
  }

  void toggleEmoji() {
    if (state.isShowEmoji) {
      focusNode.requestFocus();
      state = state.copyWith(isShowEmoji:state.isShowEmoji);
    } else {
      focusNode.unfocus();
      state = state.copyWith(isShowEmoji:true);
    }
  }
  void textSelectionWithEmoji(emoji){
    messageController.text += emoji.emoji;
    messageController.selection = TextSelection.fromPosition(
        TextPosition(offset: messageController.text.length));


  }
  void resetState() {
    state = UploadStatusState.initial();
  }
  @override
  void dispose() {

    focusNode.dispose();
    messageController.dispose();
    super.dispose();
  }

}
