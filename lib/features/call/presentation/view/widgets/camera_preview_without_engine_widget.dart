

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CameraPreviewWithoutEngine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Icon(Icons.videocam, color: Colors.white70, size: 40),
      ),
    );
  }
}