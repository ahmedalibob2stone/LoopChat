class MapSendExceptionToMassage{
  String mapExceptionToMessage(dynamic e) {
    final error = e.toString().toLowerCase();
    if (error.contains("network") || error.contains("socket")) {
      return "No internet connection. Please try again.";
    } else if (error.contains("timeout")) {
      return "Connection timeout. Please try again.";
    } else if (error.contains("firebaseauthexception")) {
      return "Failed to send verification code. Please verify your number.";
    } else {
      return "An unexpected error occurred. Please try again later.";
    }
  }

}