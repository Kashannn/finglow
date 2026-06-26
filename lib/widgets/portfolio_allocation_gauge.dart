import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/luxury_theme.dart';

class PortfolioAllocationGauge extends StatefulWidget {
  final double cryptoPct;
  final double stocksPct;
  final double cashPct;
  final double realEstatePct;

  const PortfolioAllocationGauge({
    super.key,
    required this.cryptoPct,
    required this.stocksPct,
    required this.cashPct,
    this.realEstatePct = 0.0,
  });

  @override
  State<PortfolioAllocationGauge> createState() => _PortfolioAllocationGaugeState();
}

class _PortfolioAllocationGaugeState extends State<PortfolioAllocationGauge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant PortfolioAllocationGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cryptoPct != widget.cryptoPct ||
        oldWidget.stocksPct != widget.stocksPct ||
        oldWidget.cashPct != widget.cashPct ||
        oldWidget.realEstatePct != widget.realEstatePct) {
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(200, 200),
          painter: _AllocationGaugePainter(
            cryptoPct: widget.cryptoPct,
            stocksPct: widget.stocksPct,
            cashPct: widget.cashPct,
            realEstatePct: widget.realEstatePct,
            animationValue: _animation.value,
          ),
        );
      },
    );
  }
}

class _AllocationGaugePainter extends CustomPainter {
  final double cryptoPct;
  final double stocksPct;
  final double cashPct;
  final double realEstatePct;
  final double animationValue;

  _AllocationGaugePainter({
    required this.cryptoPct,
    required this.stocksPct,
    required this.cashPct,
    required this.realEstatePct,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 12;
    const strokeWidth = 14.0;

    final basePaint = Paint()
      ..color = LuxuryColors.borderGray.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    // Draw background track
    canvas.drawCircle(center, radius, basePaint);

    final totalPct = cryptoPct + stocksPct + cashPct + realEstatePct;
    if (totalPct == 0) return;

    // Define segments (value, color, glowColor)
    final List<Map<String, dynamic>> segments = [
      if (cryptoPct > 0) {'value': cryptoPct, 'color': LuxuryColors.accentGold, 'glow': LuxuryColors.accentGold.withOpacity(0.3)},
      if (stocksPct > 0) {'value': stocksPct, 'color': LuxuryColors.trendUp, 'glow': LuxuryColors.trendUp.withOpacity(0.3)},
      if (realEstatePct > 0) {'value': realEstatePct, 'color': const Color(0xFF8B5CF6), 'glow': const Color(0xFF8B5CF6).withOpacity(0.3)}, // Purple for Real Estate
      if (cashPct > 0) {'value': cashPct, 'color': LuxuryColors.textSecondary, 'glow': LuxuryColors.textSecondary.withOpacity(0.2)},
    ];

    double startAngle = -pi / 2; // Start from top
    const double gapAngle = 0.05; // Gap between segments in radians

    for (var seg in segments) {
      final double val = seg['value'];
      final Color color = seg['color'];
      final Color glow = seg['glow'];

      // Segment angle size based on percentage
      final double sweepAngle = ((val / totalPct) * 2 * pi) * animationValue;
      if (sweepAngle <= gapAngle * 2) continue; // Skip if too small

      final rect = Rect.fromCircle(center: center, radius: radius);

      // Draw shadow glow
      final glowPaint = Paint()
        ..color = glow
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 6.0
        ..imageFilter = const ColorFilter.mode(Colors.black, BlendMode.dst)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0)
        ..strokeCap = StrokeCap.round;
      
      canvas.drawArc(
        rect,
        startAngle + gapAngle,
        sweepAngle - (gapAngle * 2),
        false,
        glowPaint,
      );

      // Draw segment path with a custom sweeping metallic shader
      final paint = Paint()
        ..shader = SweepGradient(
          colors: [
            color.withOpacity(0.4),
            color,
          ],
          stops: const [0.0, 1.0],
          transform: GradientRotation(startAngle),
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        rect,
        startAngle + gapAngle,
        sweepAngle - (gapAngle * 2),
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _AllocationGaugePainter oldDelegate) {
    return oldDelegate.cryptoPct != cryptoPct ||
        oldDelegate.stocksPct != stocksPct ||
        oldDelegate.cashPct != cashPct ||
        oldDelegate.realEstatePct != realEstatePct ||
        oldDelegate.animationValue != animationValue;
  }
}
