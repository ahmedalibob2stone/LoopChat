import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:story_view/story_view.dart';

import '../../../../../core/utilities/error/map_exception_to_massage.dart';
import '../../../../../core/utilities/network/check_internet.dart';
import '../../../../user/domain/entities/user_entity.dart';
import '../../../../user/domain/usecases/get_user_by_id_usecase.dart';
import '../../../domain/usecases/delet_statuses_usecase.dart';
import '../../../domain/usecases/mark_status_as_seen_usecase.dart';

import '../../state/story/story_status_state.dart';


class StoryViewModel extends StateNotifier<StoryState> {
  final GetUserByIdUseCase getUserByIdUseCase;
  final currentUserUid ;
  final MarkStatusAsSeenUseCase markStatusAsSeenUseCase;
  final  DeleteStatusUseCase deleteStatusUseCase;

  StoryViewModel(this.getUserByIdUseCase,this.currentUserUid,this.markStatusAsSeenUseCase,
      this.deleteStatusUseCase
      ) : super(const StoryState());

  final StoryController controller = StoryController();
  final Set<String> _seenImageUrls = {};

  final List<StreamSubscription<UserEntity>> _subs = [];
  int currentStoryIndex = 0;
  int get currentIndex => state.currentStoryIndex;
  bool get isPaused => state.isPaused;

  AsyncValue<List<UserEntity>> get seenUsers => state.seenUsers;
  MapExceptionToMassage _mapExceptionToMassage=MapExceptionToMassage();
  CheckInternetConnection _checkInternetConnection=CheckInternetConnection();

  Future<void> loadSeenUsers(List<String> seenUids) async {
    state = state.copyWith(seenUsers: const AsyncValue.loading());

    try {
      final List<UserEntity> users = [];
      for (final uid in seenUids) {
        final user = await getUserByIdUseCase(uid).first;
        if (user != null) users.add(user);
      }
      state = state.copyWith(seenUsers: AsyncValue.data(users));
    } catch (e, st) {
      state = state.copyWith(seenUsers: AsyncValue.error(e, st));
    }
  }
  void pause() {
    if (!state.isPaused) {
      controller.pause();
      state = state.copyWith(isPaused: true);
    }
  }

  void play() {
    if (state.isPaused) {
      controller.play();
      state = state.copyWith(isPaused: false);
    }
  }

  void onNextStory() {
    if (!state.isPaused) controller.next();
  }

  void onPreviousStory() {
    if (!state.isPaused) controller.previous();
  }
  Future<void> markAsSeen({
    required String statusId,
    required List<String> imageUrls,
  }) async {
    try {


      final unseenImages = imageUrls.where((url) => !_seenImageUrls.contains(url)).toList();
      if (unseenImages.isEmpty) {
        return;
      }

      await markStatusAsSeenUseCase(
        statusId: statusId,
        imageUrls: unseenImages,
        currentUserUid: currentUserUid,
      );

      _seenImageUrls.addAll(unseenImages);
      state = state.copyWith(isLoading: false, success: true, isSeen: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _mapExceptionToMassage.mapExceptionToMessage(e),
          success: false);
    }
  }

  void onStoryShow(
  {
    required String statusId,
    required List<String> imageUrls,
    required int index,
    required bool isMyStatus,
  }
  )async {

    if(isMyStatus) return;
    if (currentUserUid.isEmpty) return null;


    if (index < 0 || index >= imageUrls.length) return;
    currentStoryIndex = index;
    final imageUrl = imageUrls[index];
   // _seenImageUrls.add(imageUrl); // فقط سجل الصورة تم عرضها

     markAsSeen(statusId:statusId, imageUrls: [imageUrl]);

  }
  Future<bool> loadSeenUsersFromMap({
    required Map<String, List<String>> seenByMap,
    required List<String> photoUrls,
  }) async {
    if (photoUrls.isEmpty) {
      state = state.copyWith(seenUsers: const AsyncValue.data([]));
      return true;
    }

    final safeIndex = state.currentStoryIndex.clamp(0, photoUrls.length - 1);
    final currentPhoto = photoUrls[safeIndex];
    final uids = seenByMap[currentPhoto] ?? [];

    if (uids.isEmpty) {
      state = state.copyWith(seenUsers: const AsyncValue.data([]),infoMassage:
      'No one has viewed this status yet');
      return true;
    }
    await _loadSeenUsersByUids(uids);
    return false;
  }

  Future<void> _loadSeenUsersByUids(List<String> uids) async {
    _clearAllSubscriptions();

    state = state.copyWith(seenUsers: const AsyncValue.loading());

    final List<UserEntity> accumulated = [];

    for (final uid in uids) {
      try {
        final sub = getUserByIdUseCase(uid).listen(
              (user) {
            final already = accumulated.indexWhere((u) => u.uid == user.uid);
            if (already == -1) {
              accumulated.add(user);
            } else {
              accumulated[already] = user;
            }
            state = state.copyWith(seenUsers: AsyncValue.data(List.unmodifiable(accumulated)));
          },
          onError: (e, st) {
            state = state.copyWith(seenUsers: AsyncValue.error(e, st));
          },
        );

        _subs.add(sub);
      } catch (e, st) {
        state = state.copyWith(seenUsers: AsyncValue.error(e, st));
      }
    }
  }

  void _clearAllSubscriptions() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
  }

  Future<void> deleteImage({
    required String statusId,
    required String imageUrl,
    required List<String> currentPhotoUrls,
  }) async {
    state = state.copyWith(isLoading: true, error: null, success: false);

    try {
      if (!await _checkInternetConnection.checkInternet()) {
        state = state.copyWith(
          isLoading: false,
          error: "No internet connection",
          errorMassage: "Check your internet connection",
        );
        return;
      }

      final index = currentPhotoUrls.indexOf(imageUrl);
      if (index == -1) throw Exception("Image not found");

      final success = await deleteStatusUseCase(
        statusId: statusId,
        index: index,
        photoUrls: currentPhotoUrls,
      );

      if (success) {
        final updatedList = List<String>.from(currentPhotoUrls)..removeAt(index);
        final newCurrentIndex = state.currentStoryIndex >= updatedList.length
            ? updatedList.length - 1
            : state.currentStoryIndex;
        state = state.copyWith(
          isLoading: false,
          success: true,
          isDeleted: true,
          updatedPhotoUrls: updatedList,
          currentStoryIndex: newCurrentIndex,

          massage: "Image deleted successfully",
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          success: false,
          error: "Deletion failed",
          errorMassage: "Failed to delete image",
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        success: false,
        error: e.toString(),
        errorMassage : "Error while deleting image",
      );
    }
  }
  @override
  void dispose() {
    _clearAllSubscriptions();
    controller.dispose();
    super.dispose();
  }
}

