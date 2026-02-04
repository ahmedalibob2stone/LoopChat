import 'dart:convert';
import 'package:crypto/crypto.dart';

int getAgoraUidFromFirebaseUid(String firebaseUid) {
  final bytes = utf8.encode(firebaseUid);
  final digest = md5.convert(bytes);

  final hashBytes = digest.bytes;
  int agoraUid = (hashBytes[0] << 24) |
  (hashBytes[1] << 16) |
  (hashBytes[2] << 8) |
  (hashBytes[3]);

  return agoraUid & 0x7FFFFFFF;
}
