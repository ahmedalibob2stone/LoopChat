import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/entities/status_entity.dart';

class StatusModel extends StatusEntity {
  StatusModel({
    required super.uid,
    required super.username,
    required super.messages,
    required super.phoneNumber,
    required super.photoUrls,
    required super.profilePic,
    required super.createdAt,
    required super.statusId,
    required super.whoCanSee,
    required super.seenBy,


  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'username': username,
      'massage': messages,
      'phoneNumber': phoneNumber,
      'PhotoUrl': photoUrls,
      'createdAt': createdAt, // Firestore يقبل DateTime تلقائياً ويحوله Timestamp
      'profilePic': profilePic,
      'statusId': statusId,
      'whoCanSee': whoCanSee,
      'seenBy': seenBy,

    };
  }

  factory StatusModel.fromMap(Map<String, dynamic> map) {
    return StatusModel(
      uid: map['uid'] ?? '',
      username: map['username'] ?? '',
      messages: List<String>.from(map['massage'] ?? []),
      phoneNumber: map['phoneNumber'] ?? '',
      photoUrls: List<String>.from(map['PhotoUrl'] ?? []),
      createdAt: map['createdAt'] == null
          ? DateTime.now()
          : map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : map['createdAt'] is int
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : map['createdAt'] is DateTime
          ? map['createdAt'] as DateTime
          : DateTime.now(),


      profilePic: map['profilePic'] ?? '',
      statusId: map['statusId'] ?? '',
      whoCanSee: List<String>.from(map['whoCanSee'] ?? []),
      seenBy: Map<String, List<String>>.from(
        ((map['seenBy'] ?? {}) as Map).map((key, value) => MapEntry(key.toString(), List<String>.from(value ?? []))),
      ), // جد
    );
  }
}
