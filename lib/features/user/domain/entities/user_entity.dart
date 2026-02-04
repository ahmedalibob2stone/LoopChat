class UserEntity {
  final String uid;
  final String name;
  final String profile;
  final bool isOnline;
  final String lastSeen;
  final String phoneNumber;
  final List<String> groupId;
  final String statu;
  final List<String> blockedUsers;   // ← مهم
  final bool isBlocked;              // ← مهم

  const UserEntity({
    required this.uid,
    required this.name,
    required this.profile,
    required this.isOnline,
    required this.lastSeen,
    required this.phoneNumber,
    required this.groupId,
    required this.statu,
    required this.blockedUsers,
    required this.isBlocked,
  });

  UserEntity copyWith({
    String? uid,
    String? name,
    String? profile,
    bool? isOnline,
    String? lastSeen,
    String? phoneNumber,
    List<String>? groupId,
    String? statu,
    List<String>? blockedUsers,
    bool? isBlocked,
  }) {
    return UserEntity(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      profile: profile ?? this.profile,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      groupId: groupId ?? this.groupId,
      statu: statu ?? this.statu,
      blockedUsers: blockedUsers ?? this.blockedUsers,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }

  factory UserEntity.empty() => const UserEntity(
    uid: '',
    name: 'Guest',
    profile: '',
    isOnline: false,
    lastSeen: '',
    phoneNumber: '',
    groupId: [],
    statu: '',
    blockedUsers: [],
    isBlocked: false,
  );
}
