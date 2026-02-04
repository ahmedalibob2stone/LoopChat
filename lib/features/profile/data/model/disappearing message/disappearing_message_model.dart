
import 'package:loopchat/features/profile/domain/entities/disappearing%20message/disappearing_message_entity.dart';

class DisappearingMessageModel extends DisappearingMessageEntity {
  const DisappearingMessageModel({
    required String chatId,
    required String userId,
    required int durationInHours,
    required bool isEnabled,
  }) : super(
    chatId: chatId,
    userId: userId,
    durationInHours: durationInHours,
    isEnabled: isEnabled,
  );

  Map<String, dynamic> toMap() {
    return {
      'chatId': chatId,
      'userId': userId,
      'durationInHours': durationInHours,
      'isEnabled': isEnabled,
    };
  }

  factory DisappearingMessageModel.fromMap(Map<String, dynamic> map) {
    return DisappearingMessageModel(
      chatId: map['chatId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      durationInHours: map['durationInHours'] as int? ?? 0,
      isEnabled: map['isEnabled'] as bool? ?? false,
    );
  }
}
