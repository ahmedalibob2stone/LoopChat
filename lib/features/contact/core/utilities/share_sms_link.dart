import 'package:flutter/cupertino.dart';
import 'package:url_launcher/url_launcher.dart';

 class ShareSmsLink{
void shareSmsLink(String phoneNumber) async {
  final Uri sms = Uri.parse(
    "sms:$phoneNumber?body=Let's chat on loopchat! Download the app at https://synapsechat.com/dl/",
  );
  if (!await launchUrl(sms)) {
    debugPrint('Could not launch SMS app');
  }
}
}