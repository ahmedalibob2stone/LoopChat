import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

class MapExceptionToMassage{

  String mapExceptionToMessage(dynamic e) {
    if (e is TimeoutException) return "Connection timeout. Please try again.";
    if (e is SocketException) return "No internet connection.";
    if (e is FirebaseException) return e.message ?? "A Firebase error occurred.";

    final message = e.toString().toLowerCase();

    if (message.contains("network")) return "Network issue detected. Please retry.";
    if (message.contains("permission")) return "You don’t have permission to perform this action.";
    if (message.contains("name") || message.contains("empty")) return "Please enter a valid group name.";
    if (message.contains("user") && message.contains("select")) return "Please select at least one contact.";
    if (message.contains("file")) return "Image file is invalid or missing.";

    return "Unexpected error occurred. Please try again.";
  }

}