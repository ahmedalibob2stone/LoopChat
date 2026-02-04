
import 'agora_uid_mapp.dart';

class AgoraUtils {
  int getLocalUidSafe(String currentUserUid) {
    try {
      return getAgoraUidFromFirebaseUid(currentUserUid);
    } catch (_) {
      return 0;
    }
  }
}
