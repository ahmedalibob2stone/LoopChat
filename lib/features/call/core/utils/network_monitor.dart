import 'dart:async';
import '../../../../core/utilities/network/check_internet.dart';

class NetworkMonitor {
  CheckInternetConnection checkInternetConnection=CheckInternetConnection();

  Timer? _timer;
  Future<bool> checkInternet() async {
    try {
      return await checkInternetConnection.checkInternet();
    } catch (_) {
      return false;
    }
  }


  void start({
    required Duration interval,
    required Future<void> Function(bool isConnected) onCheck,
  }) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) async {
      final isConnected = await checkInternetConnection.checkInternet();
      await onCheck(isConnected);
    });
  }
  void stop() {
    _timer?.cancel();
  }
}
