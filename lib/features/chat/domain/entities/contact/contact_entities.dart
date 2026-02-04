class ChatContactEntity {
  final String name;
  final String prof;
  final String contactId;
  final DateTime time;
  final String lastMessage;
  final bool isOnline;
  final int unreadMessageCount;
  final String receiverId;
  final bool isSeen;
  final bool isArchived;
  final bool isLooked;
  ChatContactEntity({
    required this.name,
    required this.prof,
    required this.contactId,
    required this.time,
    required this.lastMessage,
    required this.isOnline,
    required this.unreadMessageCount,
    required this.receiverId,
    required this.isSeen,
    required this.isArchived,
    required this.isLooked,
  });
  ChatContactEntity copyWith({
    String? name,
    String? prof,
    String? contactId,
    DateTime? time,
    String? lastMessage,
    bool? isOnline,
    int? unreadMessageCount,
    String? receiverId,
    bool? isSeen,
    bool? isArchived,
    bool? isLooked,

  }) {
    return ChatContactEntity(
      name: name ?? this.name,
      prof: prof ?? this.prof,
      contactId: contactId ?? this.contactId,
      time: time ?? this.time,
      lastMessage: lastMessage ?? this.lastMessage,
      isOnline: isOnline ?? this.isOnline,
      unreadMessageCount: unreadMessageCount ?? this.unreadMessageCount,
      receiverId: receiverId ?? this.receiverId,
      isSeen: isSeen ?? this.isSeen,
      isArchived: isArchived ?? this.isArchived,
      isLooked: isLooked ?? this.isLooked,

    );
  }
}

