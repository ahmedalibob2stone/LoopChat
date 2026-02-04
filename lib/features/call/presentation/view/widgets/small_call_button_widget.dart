import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SmallCallButton extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;
  final String label;
  const SmallCallButton({required this.onTap, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: CircleAvatar(radius: 26, backgroundColor: Colors.black54, child: Icon(icon, color: Colors.white)),
        ),
        SizedBox(height: 6),
        Text(label, style: TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}
