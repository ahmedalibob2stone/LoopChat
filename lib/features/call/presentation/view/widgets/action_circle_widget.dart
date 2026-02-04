
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ActionCircle extends StatelessWidget {
  final Color backgroundColor;
  final IconData icon;
  final VoidCallback onTap;

  const ActionCircle({Key? key, required this.backgroundColor, required this.icon, required this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle, boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black26, offset: Offset(0, 6))]),
            child: Icon(icon, color: Colors.white, size: 36),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
