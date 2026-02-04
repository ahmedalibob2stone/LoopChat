import 'dart:async';

class MapVerifyExceptionToMassage{
  String mapExceptionToMessage(dynamic e) {
    if (e is TimeoutException) return "Request timed out";
    if (e.toString().contains("SocketException") || e.toString().contains("network")) {
      return "No internet connection";
    }
    if (e.toString().contains("429")) return "Too many attempts, please wait";
    if (e.toString().contains("401")) return "Wrong verification code";
    return "Unexpected error occurred";
  }

}