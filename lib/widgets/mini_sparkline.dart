import 'package:flutter/material.dart';
import '../theme/luxury_theme.dart';

class MiniSparkline extends StatelessWidget {
  final List<double> data;
  final bool isUp;
  final double width;
  final double height;

  const MiniSparkline({
    super.key,
    required this.data,
    required this.isUp,
    this.width = 70,
    this.height = 32,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _MiniSparklinePainter(data, isUp),
      ),
    );
  }
}

class _MiniSparklinePainter extends CustomPainter {
  final List<double> data;
  final bool isUp;

  _MiniSparklinePainter(this.data, this.isUp);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;

    final double minVal = data.reduce((a, b) => a < b ? a : b);
    final double maxVal = data.reduce((a, b) => a > b ? a : b);
    final double valRange = maxVal - minVal;

    final double stepX = size.width / (data.length - 1);
    final double paddingY = size.height * 0.15;
    final double usableHeight = size.height - (paddingY * 2);

    final Path path = Path();
    final double firstY = size.height - paddingY -
        ((valRange == 0) ? 0.5 : (data[0] - minVal) / valRange) * usableHeight;
    path.moveTo(0, firstY);

    for (int i = 1; i < data.length; i++) {
      final double x = i * stepX;
      final double y = size.height - paddingY -
          ((valRange == 0) ? 0.5 : (data[i] - minVal) / valRange) * usableHeight;
      path.lineTo(x, y);
    }

    final Color lineColor = isUp ? LuxuryColors.trendUp : LuxuryColors.trendDown;

    final Paint linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Draw the path
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _MiniSparklinePainter oldDelegate) {
    return oldDelegate.isUp != isUp || oldDelegate.data != data;
  }
}
