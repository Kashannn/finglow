import 'package:flutter/material.dart';
import '../models/asset.dart';
import '../theme/luxury_theme.dart';
import 'dart:ui' as ui;

class InteractiveFinancialChart extends StatefulWidget {
  final List<ChartPoint> points;
  final bool isUp;
  final String currencySymbol;

  const InteractiveFinancialChart({
    super.key,
    required this.points,
    required this.isUp,
    required this.currencySymbol,
  });

  @override
  State<InteractiveFinancialChart> createState() => _InteractiveFinancialChartState();
}

class _InteractiveFinancialChartState extends State<InteractiveFinancialChart> {
  double? _dragX;
  int _selectedIndex = -1;

  @override
  void didUpdateWidget(covariant InteractiveFinancialChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset selection if points change
    if (oldWidget.points != widget.points) {
      _selectedIndex = -1;
      _dragX = null;
    }
  }

  void _handleDrag(double localX, double totalWidth) {
    if (widget.points.isEmpty) return;
    setState(() {
      _dragX = localX.clamp(0.0, totalWidth);
      // Find the closest point index based on horizontal position
      final double stepX = totalWidth / (widget.points.length - 1);
      _selectedIndex = (_dragX! / stepX).round().clamp(0, widget.points.length - 1);
    });
  }

  void _clearDrag() {
    setState(() {
      _dragX = null;
      _selectedIndex = -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        return GestureDetector(
          onHorizontalDragStart: (details) => _handleDrag(details.localPosition.dx, width),
          onHorizontalDragUpdate: (details) => _handleDrag(details.localPosition.dx, width),
          onHorizontalDragEnd: (_) => _clearDrag(),
          onTapDown: (details) => _handleDrag(details.localPosition.dx, width),
          onTapUp: (_) => _clearDrag(),
          child: CustomPaint(
            size: Size(width, height),
            painter: _FinancialChartPainter(
              points: widget.points,
              isUp: widget.isUp,
              selectedIndex: _selectedIndex,
              dragX: _dragX,
              currencySymbol: widget.currencySymbol,
            ),
          ),
        );
      },
    );
  }
}

class _FinancialChartPainter extends CustomPainter {
  final List<ChartPoint> points;
  final bool isUp;
  final int selectedIndex;
  final double? dragX;
  final String currencySymbol;

  _FinancialChartPainter({
    required this.points,
    required this.isUp,
    required this.selectedIndex,
    required this.dragX,
    required this.currencySymbol,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final values = points.map((p) => p.value).toList();
    final double minVal = values.reduce((a, b) => a < b ? a : b);
    final double maxVal = values.reduce((a, b) => a > b ? a : b);
    final double valRange = maxVal - minVal;

    final double stepX = size.width / (points.length - 1);
    const double paddingY = 24.0;
    final double usableHeight = size.height - (paddingY * 2);

    // Generate path coordinates
    final List<Offset> coordinates = [];
    for (int i = 0; i < points.length; i++) {
      final double x = i * stepX;
      final double percentY = (valRange == 0) ? 0.5 : (points[i].value - minVal) / valRange;
      final double y = size.height - paddingY - (percentY * usableHeight);
      coordinates.add(Offset(x, y));
    }

    // 1. Draw horizontal background guidelines (Luxury tech style)
    final gridPaint = Paint()
      ..color = LuxuryColors.borderGray.withOpacity(0.3)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    final guidelineY1 = size.height - paddingY;
    final guidelineY2 = size.height - paddingY - (0.5 * usableHeight);
    final guidelineY3 = size.height - paddingY - usableHeight;

    canvas.drawLine(Offset(0, guidelineY1), Offset(size.width, guidelineY1), gridPaint);
    canvas.drawLine(Offset(0, guidelineY2), Offset(size.width, guidelineY2), gridPaint);
    canvas.drawLine(Offset(0, guidelineY3), Offset(size.width, guidelineY3), gridPaint);

    // 2. Build curve path
    final Path path = Path();
    path.moveTo(coordinates[0].dx, coordinates[0].dy);
    for (int i = 1; i < coordinates.length; i++) {
      // Draw bezier curves for smoothness
      final double prevX = coordinates[i - 1].dx;
      final double prevY = coordinates[i - 1].dy;
      final double currX = coordinates[i].dx;
      final double currY = coordinates[i].dy;
      
      final double controlX1 = prevX + (currX - prevX) / 2;
      final double controlY1 = prevY;
      final double controlX2 = prevX + (currX - prevX) / 2;
      final double controlY2 = currY;

      path.cubicTo(controlX1, controlY1, controlX2, controlY2, currX, currY);
    }

    // 3. Draw gradient fill below path
    final Path fillPath = Path.from(path);
    fillPath.lineTo(size.width, size.height - paddingY);
    fillPath.lineTo(0, size.height - paddingY);
    fillPath.close();

    final Color trendColor = isUp ? LuxuryColors.trendUp : LuxuryColors.trendDown;
    final fillGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        trendColor.withOpacity(0.24),
        trendColor.withOpacity(0.0),
      ],
    );

    final Paint fillPaint = Paint()
      ..shader = fillGradient.createShader(Rect.fromLTRB(0, paddingY, size.width, size.height - paddingY))
      ..style = PaintingStyle.fill;
    
    canvas.drawPath(fillPath, fillPaint);

    // 4. Draw neon glowing shadow line
    final Paint glowPaint = Paint()
      ..color = trendColor.withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..imageFilter = ui.ImageFilter.blur(sigmaX: 4.0, sigmaY: 4.0);

    canvas.drawPath(path, glowPaint);

    // Draw main sharp line
    final Paint linePaint = Paint()
      ..color = trendColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);

    // 5. Draw playhead interaction if active
    if (dragX != null && selectedIndex >= 0 && selectedIndex < coordinates.length) {
      final selectedPoint = coordinates[selectedIndex];
      final originalPoint = points[selectedIndex];

      // Draw playhead dashed/faint line
      final playheadPaint = Paint()
        ..color = LuxuryColors.accentGold.withOpacity(0.4)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;
      
      // Simulating vertical dashed line
      double startY = paddingY;
      const double dashHeight = 5.0;
      const double dashSpace = 4.0;
      while (startY < size.height - paddingY) {
        canvas.drawLine(
          Offset(selectedPoint.dx, startY),
          Offset(selectedPoint.dx, (startY + dashHeight).clamp(paddingY, size.height - paddingY)),
          playheadPaint,
        );
        startY += dashHeight + dashSpace;
      }

      // Simulating horizontal dashed line
      double startX = 0;
      const double hDashWidth = 5.0;
      const double hDashSpace = 4.0;
      while (startX < size.width) {
        canvas.drawLine(
          Offset(startX, selectedPoint.dy),
          Offset((startX + hDashWidth).clamp(0.0, size.width), selectedPoint.dy),
          playheadPaint,
        );
        startX += hDashWidth + hDashSpace;
      }

      // Draw intersecting gold ring and glowing dot
      final outerRingPaint = Paint()
        ..color = LuxuryColors.accentGold.withOpacity(0.3)
        ..style = PaintingStyle.fill;
      final innerDotPaint = Paint()
        ..color = LuxuryColors.accentGold
        ..style = PaintingStyle.fill;

      canvas.drawCircle(selectedPoint, 8.0, outerRingPaint);
      canvas.drawCircle(selectedPoint, 4.0, innerDotPaint);

      // Draw custom interactive tooltip
      _drawTooltip(canvas, size, selectedPoint, originalPoint);
    }
  }

  void _drawTooltip(Canvas canvas, Size size, Offset point, ChartPoint original) {
    final String priceText = '$currencySymbol${original.value.toStringAsFixed(2)}';
    
    // Format timestamp nicely
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final String dateText = '${months[original.time.month - 1]} ${original.time.day}, ${original.time.year}';

    final textPainterPrice = TextPainter(
      text: TextSpan(
        text: priceText,
        style: const TextStyle(
          color: LuxuryColors.textPrimary,
          fontSize: 14.0,
          fontWeight: FontWeight.bold,
          fontFamily: 'SpaceGrotesk',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final textPainterDate = TextPainter(
      text: TextSpan(
        text: dateText,
        style: const TextStyle(
          color: LuxuryColors.textSecondary,
          fontSize: 11.0,
          fontFamily: 'Outfit',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final tooltipWidth = [textPainterPrice.width, textPainterDate.width].reduce((a, b) => a > b ? a : b) + 24.0;
    const tooltipHeight = 48.0;

    // Shift tooltip left or right depending on playhead position to avoid overflow
    double tooltipX = point.dx - (tooltipWidth / 2);
    if (tooltipX < 8.0) {
      tooltipX = 8.0;
    } else if (tooltipX + tooltipWidth > size.width - 8.0) {
      tooltipX = size.width - tooltipWidth - 8.0;
    }

    // Position above the point, with fallback below if near top
    double tooltipY = point.dy - tooltipHeight - 16.0;
    if (tooltipY < 8.0) {
      tooltipY = point.dy + 16.0; // Draw below point
    }

    final tooltipRect = Rect.fromLTWH(tooltipX, tooltipY, tooltipWidth, tooltipHeight);
    final RRect rrect = RRect.fromRectAndRadius(tooltipRect, const Radius.circular(8.0));

    // Draw background with subtle gold glow
    final bgPaint = Paint()
      ..color = LuxuryColors.cardBg
      ..style = PaintingStyle.fill;
    
    final borderPaint = Paint()
      ..color = LuxuryColors.accentGold.withOpacity(0.6)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final shadowPaint = Paint()
      ..color = LuxuryColors.accentGold.withOpacity(0.12)
      ..imageFilter = ui.ImageFilter.blur(sigmaX: 4.0, sigmaY: 4.0)
      ..style = PaintingStyle.fill;

    canvas.drawRRect(rrect, shadowPaint);
    canvas.drawRRect(rrect, bgPaint);
    canvas.drawRRect(rrect, borderPaint);

    // Draw text inside
    textPainterPrice.paint(
      canvas,
      Offset(tooltipX + 12.0, tooltipY + 8.0),
    );
    textPainterDate.paint(
      canvas,
      Offset(tooltipX + 12.0, tooltipY + 26.0),
    );
  }

  @override
  bool shouldRepaint(covariant _FinancialChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.isUp != isUp ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.dragX != dragX ||
        oldDelegate.currencySymbol != currencySymbol;
  }
}
