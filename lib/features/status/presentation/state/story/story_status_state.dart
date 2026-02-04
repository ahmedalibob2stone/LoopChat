import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../user/domain/entities/user_entity.dart';

class StoryState {
  final bool isPaused;
  final int currentStoryIndex;
  final AsyncValue<List<UserEntity>> seenUsers;
  final String? massage;
  final bool isLoading;
  final bool success;
  final String? error;
  final bool isSeen;
  final bool isDeleted;
  final List<String> updatedPhotoUrls;
  final String? errorMassage;
  final String? infoMassage;
  final Set<String> seenImageUrls;
  final bool isFullySeen;



  const StoryState({
    this.isPaused = false,
    this.currentStoryIndex = 0,
    this.seenUsers = const AsyncValue.data([]),
    this.massage,
    this.isLoading = false,
    this.isSeen = false,
    this.success = false,
    this.error,
    this.isDeleted = false,
    this.updatedPhotoUrls = const [],
    this.errorMassage,
    this.infoMassage,
    this.seenImageUrls = const {},
    this.isFullySeen = false,

  });

  StoryState copyWith({
    bool? isPaused,
    int? currentStoryIndex,
    AsyncValue<List<UserEntity>>? seenUsers,
    String? massage,
    bool? isLoading,
    bool? success,
    String? error,
    bool? isSeen,
    bool? isDeleted,
    List<String>? updatedPhotoUrls,
    String? errorMassage,
    String? infoMassage,
    Set<String>? seenImageUrls,
    bool?isFullySeen,


  }) {
    return StoryState(
      isPaused: isPaused ?? this.isPaused,
      currentStoryIndex: currentStoryIndex ?? this.currentStoryIndex,
      seenUsers: seenUsers ?? this.seenUsers,
      massage: massage ?? this.massage,
      isLoading: isLoading ?? this.isLoading,
      success: success ?? this.success,
      error: error,
      isSeen: isSeen ?? this.isSeen,
      isDeleted: isDeleted ?? this.isDeleted,
      updatedPhotoUrls: updatedPhotoUrls ?? this.updatedPhotoUrls,
      errorMassage: errorMassage ?? this.errorMassage,
      infoMassage: infoMassage ?? this.infoMassage,
      seenImageUrls: seenImageUrls ?? this.seenImageUrls,
      isFullySeen: isFullySeen ?? this.isFullySeen,


    );
  }
}
