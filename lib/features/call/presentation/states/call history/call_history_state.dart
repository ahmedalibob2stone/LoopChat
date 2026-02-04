class CallDisplayModel {
  final String id;
  final String name;
  final String imageUrl;
  final bool isVideo;
  final DateTime time;
  final bool isGroup;
  final bool hasDialled;
  final String status;
  final String? receiverId;
  final List<String>? membersUid;

  CallDisplayModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.isVideo,
    required this.time,
    required this.isGroup,
    required this.hasDialled,
    required this.status,
    required this.receiverId,
    required this.membersUid,
  });
}