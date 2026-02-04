import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class StatusRing extends StatelessWidget {
  final String imageUrl;
  final int totalStories;
  final List<bool> seenStatusList;

  final double size;

  const StatusRing({
    Key? key,
    required this.imageUrl,
    required this.totalStories,
    required this.seenStatusList,
    this.size = 70,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _StatusRingPainter(
              totalStories: totalStories,
              seenStatusList: seenStatusList,
            ),
          ),
          CircleAvatar(
            radius: size / 2 - 6,
            backgroundImage: CachedNetworkImageProvider(imageUrl),
          ),

        ],
      ),
    );
  }
}

class _StatusRingPainter extends CustomPainter {
  final int totalStories;
  final List<bool> seenStatusList;

  _StatusRingPainter({
    required this.totalStories,
    required this.seenStatusList,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (totalStories == 0) return;

    final strokeWidth = 4.0;
    final gap = 4.0;
    final center = size.center(Offset.zero);
    final radius = (size.width / 2) - strokeWidth;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = (2 * 3.1415926535) / totalStories;
    final gapAngle = gap / radius;

    double startAngle = -3.1415926535 / 2;

    for (int i = 0; i < totalStories; i++) {
      paint.color = seenStatusList[i] ? Colors.grey.shade400 : Colors.green;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle - gapAngle,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
