import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:giphy_get/giphy_get.dart';

class PickGifs{
  Future<GiphyGif?> PickGif(BuildContext context) async {
    try {
      final gif = await GiphyGet.getGif(
        context: context,
        apiKey: 'UuTDSoXi6i1aRcD17AQOb67pjT9bu623',
        lang: GiphyLanguage.english,
      );
      return gif;
    } catch (e) {
      ShowSnakBar(context: context, content: 'حدث خطأ أثناء اختيار GIF: $e');
      return null;
    }
  }
  void ShowSnakBar({ required String content, required BuildContext context}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(content),
    ));
  }
}