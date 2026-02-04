class MemberDisplayData {
  final String uid;
  final String name;
  final String phoneNumber;
  final String profileImage;
  final bool isOwner;
  final bool isAdmin;
  final List<String> availableActions;

  MemberDisplayData({
    required this.uid,
    required this.name,
    required this.phoneNumber,
    required this.profileImage,
    required this.isOwner,
    required this.isAdmin,
    required this.availableActions,
  });
}
