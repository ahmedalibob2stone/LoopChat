import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/entities/block/block_user_model.dart';

class BlockModel extends BlockEntity {
  const BlockModel({
    required String blockId,
    required String blockedUserId,
    DateTime? blockedAt,
  }) : super(
      blockId:blockId,
      blockedUserId: blockedUserId,
      blockedAt: blockedAt);

  Map<String, dynamic> toMap() {
    return {
      'blockId': blockId,
      'blockedUserId': blockedUserId,
      'blockedAt': blockedAt,
    };
  }

  factory BlockModel.fromMap(Map<String, dynamic> map, String docId) {
    return BlockModel(
      blockId: docId,
      blockedUserId: map['blockedUserId'] ?? '',
      blockedAt: map['blockedAt'] != null
          ? (map['blockedAt'] as Timestamp).toDate()
          : null,
    );
  }
}
