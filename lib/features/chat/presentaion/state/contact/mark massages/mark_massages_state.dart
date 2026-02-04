

class MarkMassagesState {
  final bool isLoading;

  final bool isMarkingAsSeen;

  final String? markSeenError;


  MarkMassagesState({
    this.isLoading = false,

    this.isMarkingAsSeen=false,
    this.markSeenError,

  });

  MarkMassagesState copyWith({
    bool? isLoading,
    bool? isMarkingAsSeen,
    String? markSeenError,
  }) {
    return MarkMassagesState(
      isLoading: isLoading ?? this.isLoading,

      isMarkingAsSeen: isMarkingAsSeen ?? this.isMarkingAsSeen,
      markSeenError: markSeenError,



    );
  }
}
