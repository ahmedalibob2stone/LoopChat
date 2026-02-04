import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;


class CheckInternetConnection {
  final CheckInternet _checker = CheckInternet();

  Future<bool> checkInternet() async {
    return await _checker.isConnected();
  }
}



class CheckInternet {
  final Connectivity _connectivity = Connectivity();

  Future<bool> hasInternetViaHttp() async {
    try {
      final response = await http
          .get(Uri.parse('https://google.com'))
          .timeout(const Duration(seconds: 2));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> hasInternetViaDNS() async {
    var connectivityResult = await _connectivity.checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      return false;
    }
    try {

      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 2));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool>isConnected() async {
    try {
      final response = await http
          .get(Uri.parse('https://example.com'))
          .timeout(const Duration(seconds: 2));

      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (_) {
      return false;
    }
  }
}
