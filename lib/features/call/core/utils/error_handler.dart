import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

class ErrorHandler {
  String buildMessage(String actionDescription, dynamic error) {
    return "$actionDescription failed. ${_mapExceptionToMessage(error)}";
  }

  String _mapExceptionToMessage(dynamic e) {
    if (e is TimeoutException) return "Connection timeout. Please try again.";
    if (e.toString().contains("SocketException") ||
        e.toString().contains("network")) {
      return "No internet connection.";
    }
    if (e is FirebaseException) return e.message ?? "A Firebase error occurred.";
    return "An unexpected error occurred. Please try again.";
  }
}
