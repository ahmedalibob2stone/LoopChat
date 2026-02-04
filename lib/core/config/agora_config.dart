import 'package:flutter_dotenv/flutter_dotenv.dart';

class AgoraConfig {
  static String get appId => dotenv.env['AGORA_APP_ID']!;
  static String get appCertificate => dotenv.env['AGORA_APP_CERTIFICATE']!;
}
