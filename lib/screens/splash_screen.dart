import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/luxury_theme.dart';
import '../state/portfolio_state.dart';
import 'main_navigation_holder.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _scanController;
  late Animation<double> _scanAnimation;
  String _statusText = 'Secure Biometrics Active';
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _scanAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _scanController,
        curve: Curves.easeInOut,
      ),
    );

    // Auto-trigger scanning after a short delay
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() {
          _statusText = 'Scanning FaceID...';
        });
        _scanController.forward().then((_) {
          if (mounted) {
            setState(() {
              _statusText = 'Access Granted';
              _isSuccess = true;
            });
            Future.delayed(const Duration(milliseconds: 600), () {
              if (mounted) {
                final state = PortfolioProvider.of(context);
                if (state.hasCompletedOnboarding) {
                  Navigator.of(context).pushReplacement(
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          const MainNavigationHolder(),
                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                      transitionDuration: const Duration(milliseconds: 800),
                    ),
                  );
                } else {
                  Navigator.of(context).pushReplacement(
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          const OnboardingScreen(),
                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                      transitionDuration: const Duration(milliseconds: 800),
                    ),
                  );
                }
              }
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LuxuryColors.primaryBg,
      body: SafeArea(
        child: Stack(
          children: [
            // Center scanning interface
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Glowing shield fingerprint icon
                  AnimatedBuilder(
                    animation: _scanAnimation,
                    builder: (context, child) {
                      return CustomPaint(
                        size: const Size(140, 160),
                        painter: _BiometricShieldPainter(
                          progress: _scanAnimation.value,
                          isSuccess: _isSuccess,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 48.0),
                  
                  // Brand title in Space Grotesk
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Fin',
                        style: LuxuryTheme.headlineStyle(size: 36.0, color: LuxuryColors.textPrimary),
                      ),
                      Text(
                        'Glow',
                        style: LuxuryTheme.headlineStyle(size: 36.0, color: LuxuryColors.accentGold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                  
                  // Tagline in Outfit
                  Text(
                    '"Wealth, illuminated."',
                    style: LuxuryTheme.bodyStyle(size: 14.0, color: LuxuryColors.textSecondary, weight: FontWeight.w300),
                  ),
                ],
              ),
            ),
            
            // Bottom status line
            Positioned(
              left: 0,
              right: 0,
              bottom: 40.0,
              child: Column(
                children: [
                  const SizedBox(
                    width: 20.0,
                    height: 20.0,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.0,
                      valueColor: AlwaysStoppedAnimation<Color>(LuxuryColors.accentGold),
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  Text(
                    _statusText,
                    style: LuxuryTheme.labelStyle(size: 13.0, color: _isSuccess ? LuxuryColors.trendUp : LuxuryColors.textSecondary),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _BiometricShieldPainter extends CustomPainter {
  final double progress;
  final bool isSuccess;

  _BiometricShieldPainter({required this.progress, required this.isSuccess});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final w = size.width;
    final h = size.height;

    // 1. Draw shield outline path
    final Path shieldPath = Path();
    shieldPath.moveTo(w * 0.5, h * 0.05); // Top center
    shieldPath.quadraticBezierTo(w * 0.85, h * 0.05, w * 0.9, h * 0.2); // Top right curves
    shieldPath.quadraticBezierTo(w * 0.9, h * 0.65, w * 0.5, h * 0.95); // Right down to bottom point
    shieldPath.quadraticBezierTo(w * 0.1, h * 0.65, w * 0.1, h * 0.2); // Left down to bottom point
    shieldPath.quadraticBezierTo(w * 0.15, h * 0.05, w * 0.5, h * 0.05); // Top left curves

    // Draw gold shield glow
    final Color shieldColor = isSuccess ? LuxuryColors.trendUp : LuxuryColors.accentGold;
    final shieldGlowPaint = Paint()
      ..color = shieldColor.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);
    canvas.drawPath(shieldPath, shieldGlowPaint);

    final shieldPaint = Paint()
      ..color = shieldColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawPath(shieldPath, shieldPaint);

    // 2. Draw fingerprint ridges
    final Rect printRect = Rect.fromCenter(center: center, width: w * 0.5, height: h * 0.5);
    final fingerPaint = Paint()
      ..color = LuxuryColors.textSecondary.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    // Simulated fingerprint ridges (nested arches)
    for (int i = 0; i < 5; i++) {
      final double scale = 0.2 + (i * 0.16);
      final r = Rect.fromCenter(
        center: Offset(center.dx, center.dy + (10.0 * (1.0 - scale))),
        width: printRect.width * scale,
        height: printRect.height * scale * 1.3,
      );
      canvas.drawArc(r, pi, pi, false, fingerPaint);
    }
    // Vertical base line
    canvas.drawLine(
      Offset(center.dx, center.dy),
      Offset(center.dx, center.dy + h * 0.18),
      fingerPaint,
    );

    // 3. Draw scanning laser overlay sweep
    if (progress > 0.0 && progress < 1.0) {
      canvas.save();
      // Clip to shield so scan glow doesn't bleed out of shield
      canvas.clipPath(shieldPath);

      final double scanY = h * 0.05 + (h * 0.9) * progress;

      // Laser horizontal line paint
      final laserPaint = Paint()
        ..color = LuxuryColors.accentGold
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke;

      // Horizontal line inside shield
      canvas.drawLine(
        Offset(w * 0.12, scanY),
        Offset(w * 0.88, scanY),
        laserPaint,
      );

      // Gold sweep glow behind laser
      final laserGlowPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            LuxuryColors.accentGold.withOpacity(0.2),
            LuxuryColors.accentGold.withOpacity(0.0),
          ],
        ).createShader(Rect.fromLTRB(0, scanY - 30.0, w, scanY))
        ..style = PaintingStyle.fill;

      canvas.drawRect(
        Rect.fromLTRB(w * 0.12, scanY - 30.0, w * 0.88, scanY),
        laserGlowPaint,
      );

      // Draw highlighted golden fingerprint ridges under laser
      final scanFingerPaint = Paint()
        ..color = LuxuryColors.accentGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;

      // Clip specifically to a thin band around the laser line
      canvas.clipRect(Rect.fromLTRB(0, scanY - 12.0, w, scanY + 4.0));
      for (int i = 0; i < 5; i++) {
        final double scale = 0.2 + (i * 0.16);
        final r = Rect.fromCenter(
          center: Offset(center.dx, center.dy + (10.0 * (1.0 - scale))),
          width: printRect.width * scale,
          height: printRect.height * scale * 1.3,
        );
        canvas.drawArc(r, pi, pi, false, scanFingerPaint);
      }
      canvas.drawLine(
        Offset(center.dx, center.dy),
        Offset(center.dx, center.dy + h * 0.18),
        scanFingerPaint,
      );

      canvas.restore();
    }

    // 4. Success state full green glowing fingerprint
    if (isSuccess) {
      final successFingerPaint = Paint()
        ..color = LuxuryColors.trendUp
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;

      for (int i = 0; i < 5; i++) {
        final double scale = 0.2 + (i * 0.16);
        final r = Rect.fromCenter(
          center: Offset(center.dx, center.dy + (10.0 * (1.0 - scale))),
          width: printRect.width * scale,
          height: printRect.height * scale * 1.3,
        );
        canvas.drawArc(r, pi, pi, false, successFingerPaint);
      }
      canvas.drawLine(
        Offset(center.dx, center.dy),
        Offset(center.dx, center.dy + h * 0.18),
        successFingerPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BiometricShieldPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isSuccess != isSuccess;
  }
}
