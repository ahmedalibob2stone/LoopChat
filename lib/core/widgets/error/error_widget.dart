import 'package:flutter/material.dart';

class ErrorScreanWidget extends StatelessWidget {
  final String error;
  const ErrorScreanWidget({
    Key? key,
    required this.error,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(error),
    );
  }
}



