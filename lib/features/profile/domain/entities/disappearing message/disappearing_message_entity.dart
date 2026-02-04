// 📁 profile/domain/entities/disappearing_message_entity.dart

import 'package:equatable/equatable.dart';

class DisappearingMessageEntity extends Equatable {
  final String chatId;
  final String userId;
  final int durationInHours;
  final bool isEnabled;

  const DisappearingMessageEntity({
    required this.chatId,
    required this.userId,
    required this.durationInHours,
    required this.isEnabled,
  });

  @override
  List<Object?> get props => [chatId, userId, durationInHours, isEnabled];
}
