
  import '../repositories/status_repository.dart';

  class MarkStatusAsSeenUseCase {
    final IStatusRepository repository;

    MarkStatusAsSeenUseCase({required this.repository});

    Future<void> call({
      required String statusId,
      required List<String> imageUrls,
      required String currentUserUid,
    }) async {
      await repository.markStatusAsSeen(
        statusId: statusId,

        currentUserUid: currentUserUid, imageUrls: imageUrls,
      );
    }
  }
