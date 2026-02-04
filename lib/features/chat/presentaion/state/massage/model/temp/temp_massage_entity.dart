import 'dart:io';

import '../../../../../core/utilties/helpers/message_type_enum.dart';


class TempMessage {
  final String id;
  final File? file;
  final String text;
  final String gifUrl;
  final String link;
  final String? uploadedUrl;
  final EnumData type;
  final DateTime time;
  final double progress;
  final bool isUploaded;
  final bool isSentToServer;
  final String? serverMessageId;
  final String chatId;

  final String? repliedText;
  final EnumData? repliedMessageType;

  TempMessage({
    required this.id,
    this.file,
    this.uploadedUrl,
    required this.type,
    required this.text,
    required this.link,
    required this.gifUrl,
    required this.time,
    this.progress = 0.0,
    this.isUploaded = false,
    this.isSentToServer = false,
    this.serverMessageId,
    required this.chatId,
    this.repliedText,
    this.repliedMessageType,
  });

  TempMessage copyWith({
    String? id,
    File? file,
    String? uploadedUrl,
    EnumData? type,
    DateTime? time,
    double? progress,
    bool? isUploaded,
    bool? isSentToServer,
    String? serverMessageId,
    String? text,
    String? gifUrl,
    String? link,
    String? repliedText,
    EnumData? repliedMessageType,
    String? chatId,
  }) {
    return TempMessage(
      id: id ?? this.id,
      file: file ?? this.file,
      uploadedUrl: uploadedUrl ?? this.uploadedUrl,
      type: type ?? this.type,
      time: time ?? this.time,
      progress: progress ?? this.progress,
      isUploaded: isUploaded ?? this.isUploaded,
      isSentToServer: isSentToServer ?? this.isSentToServer,
      text: text ?? this.text,
      gifUrl: gifUrl ?? this.gifUrl,
      link: link ?? this.link,
      serverMessageId: serverMessageId ?? this.serverMessageId,
      chatId: chatId ?? this.chatId,
      repliedText: repliedText ?? this.repliedText,
      repliedMessageType: repliedMessageType ?? this.repliedMessageType,
    );
  }

  bool get showProgress => type != EnumData.text && !isSentToServer;

  double? get progressValue => isUploaded ? null : progress;
}