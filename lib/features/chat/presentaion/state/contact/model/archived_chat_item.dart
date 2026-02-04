class ArchivedChatItem {
  final String id;
  final bool isGroup;
  final String name;
  final String lastMessage;
  final DateTime time;
  final String profilePic;
  final bool iBlocked;
  final bool heBlocked;
  final bool isLocked;


  ArchivedChatItem({
    required this.id,
    required this.isGroup,
    required this.name,
    required this.lastMessage,
    required this.time,
    required this.profilePic,
    this.iBlocked = false,
    this.heBlocked = false,
    this.isLocked = false,

  });

}
