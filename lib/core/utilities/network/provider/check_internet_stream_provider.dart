import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

final checkInternetStreamProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();

  await for (final status in connectivity.onConnectivityChanged) {
    if (status == ConnectivityResult.none) {
      yield false;
    } else {
      try {
        final lookup = await InternetAddress.lookup('google.com')
            .timeout(const Duration(seconds: 2));
        yield lookup.isNotEmpty && lookup[0].rawAddress.isNotEmpty;
      } catch (_) {
        yield false;
      }
    }
  }
});
