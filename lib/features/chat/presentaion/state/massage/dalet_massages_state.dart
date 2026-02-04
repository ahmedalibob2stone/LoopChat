class DaletMassagesState {
  final bool isDeleting;
  final String? error;

  const DaletMassagesState({
    this.isDeleting = false,
    this.error,
  });

  DaletMassagesState copyWith({
    bool? isDeleting,
    String? error,
  }) {
    return DaletMassagesState(
      isDeleting: isDeleting ?? this.isDeleting,
      error: error ?? this.error,
    );
  }
}