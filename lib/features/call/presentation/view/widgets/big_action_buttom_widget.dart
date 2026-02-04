
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class BigActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color colors;
  const BigActionButton({Key? key, required this.icon, required this.onTap,required this.colors}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(color:colors, shape: BoxShape.circle, boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black26, offset: Offset(0, 6))]),
        child: Icon(icon, color: Colors.white, size: 34),
      ),
    );
  }
}
