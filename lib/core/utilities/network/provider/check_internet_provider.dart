import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../check_internet.dart';

final checkInternetProvider = Provider<CheckInternet>((ref) {
  return CheckInternet();
});
