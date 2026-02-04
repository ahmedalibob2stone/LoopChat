import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatLockLocalDataSource {

  ChatLockLocalDataSource();
  final LocalAuthentication _localAuth = LocalAuthentication();

  Future<bool> authenticateBiometric() async {
    try {
      final canBiometrics = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();

      print("📲 canBiometrics: $canBiometrics, isSupported: $isSupported");

      if (!canBiometrics || !isSupported) {
        print("⚠️ الجهاز لا يدعم البصمة.");
        return false;
      }

      // ⚡ تأخير بسيط لضمان أن الواجهة ظهرت أولًا قبل استدعاء المصادقة
      await Future.delayed(const Duration(milliseconds: 400));

      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'قم بوضع إصبعك للتحقق من هويتك',
        options: const AuthenticationOptions(
          biometricOnly: true ,
          stickyAuth: true,
          useErrorDialogs: true,

        ),
      );

      print("🔐 didAuthenticate: $didAuthenticate");
      return didAuthenticate;
    } catch (e) {
      print("❌ خطأ أثناء المصادقة: $e");
      return false;
    }
  }


  Future<void> lockChat(String chatId) async {

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('chat_locked_$chatId', true);


  }

  Future<void> unlockChat(String chatId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('chat_locked_$chatId', false);
  }

  Future<bool> isChatLocked(String chatId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('chat_locked_$chatId') ?? false;
  }

}
