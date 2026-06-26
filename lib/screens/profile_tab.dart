import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/luxury_theme.dart';
import '../state/portfolio_state.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  void _simulateExport(BuildContext context, String type) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return _ExportDialog(type: type);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = PortfolioProvider.of(context);

    return SafeArea(
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        children: [
          // User profile details
          Center(
            child: Column(
              children: [
                // Luxury Avatar (gold gradient monogram)
                Container(
                  width: 84.0,
                  height: 84.0,
                  decoration: BoxDecoration(
                    gradient: LuxuryGradients.goldButton,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: LuxuryColors.accentGold.withOpacity(0.35),
                        blurRadius: 20.0,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'KA',
                    style: LuxuryTheme.headlineStyle(size: 30.0, color: LuxuryColors.onAccent),
                  ),
                ),
                const SizedBox(height: 16.0),
                // Name
                Text(
                  'Kashan Ashraf',
                  style: LuxuryTheme.headlineStyle(size: 22.0),
                ),
                const SizedBox(height: 8.0),
                // Investor Tag Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
                  decoration: BoxDecoration(
                    color: LuxuryColors.accentGold.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(color: LuxuryColors.accentGold.withOpacity(0.4), width: 1.0),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.shield_outlined, color: LuxuryColors.accentGold, size: 14.0),
                      const SizedBox(width: 6.0),
                      Text(
                        'Aggressive Growth',
                        style: LuxuryTheme.headlineStyle(size: 12.0, color: LuxuryColors.accentGold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32.0),

          // Custom Volatility Risk Wave Chart
          Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: LuxuryColors.cardBg,
              borderRadius: BorderRadius.circular(24.0),
              border: Border.all(color: LuxuryColors.borderGray, width: 1.0),
              boxShadow: LuxuryShadows.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Risk Profile Metrics',
                      style: LuxuryTheme.headlineStyle(size: 15.0),
                    ),
                    Text(
                      'Sharpe: 2.85',
                      style: LuxuryTheme.dataStyle(size: 12.0, color: LuxuryColors.accentGold),
                    ),
                  ],
                ),
                const SizedBox(height: 6.0),
                Text(
                  'Portfolio volatility mapping vs market standards.',
                  style: LuxuryTheme.labelStyle(size: 11.0),
                ),
                const SizedBox(height: 20.0),
                // Custom performance area chart
                const SizedBox(
                  height: 120,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _RiskWaveChartPainter(),
                  ),
                ),
                const SizedBox(height: 16.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildLegendDot('Portfolio Returns', LuxuryColors.trendUp),
                    _buildLegendDot('Benchmark', LuxuryColors.accentGold),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 28.0),

          // Settings list title
          Text(
            'Security & Preferences',
            style: LuxuryTheme.headlineStyle(size: 16.0),
          ),
          const SizedBox(height: 12.0),

          // Settings Cards
          Container(
            decoration: BoxDecoration(
              color: LuxuryColors.cardBg,
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(color: LuxuryColors.borderGray, width: 1.0),
              boxShadow: LuxuryShadows.card,
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(
              color: Colors.transparent,
              child: Column(
              children: [
                // Biometrics Switch Tile
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
                  leading: const Icon(Icons.fingerprint_rounded, color: LuxuryColors.accentGold),
                  title: Text(
                    'Biometric Security',
                    style: LuxuryTheme.bodyStyle(size: 14.0),
                  ),
                  subtitle: Text(
                    'Use FaceID/TouchID on startup',
                    style: LuxuryTheme.labelStyle(size: 11.0),
                  ),
                  trailing: CupertinoSwitch(
                    value: state.biometricEnabled,
                    activeColor: LuxuryColors.accentGold,
                    trackColor: LuxuryColors.surfaceAlt,
                    onChanged: (val) {
                      state.toggleBiometrics(val);
                    },
                  ),
                ),
                const Divider(color: LuxuryColors.borderGray, height: 1.0),

                // Base Currency Dropdown selection
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
                  leading: const Icon(Icons.currency_exchange_rounded, color: LuxuryColors.accentGold),
                  title: Text(
                    'Base Currency',
                    style: LuxuryTheme.bodyStyle(size: 14.0),
                  ),
                  subtitle: Text(
                    'Select standard reporting unit',
                    style: LuxuryTheme.labelStyle(size: 11.0),
                  ),
                  trailing: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: state.currencyCode,
                      dropdownColor: LuxuryColors.cardBg,
                      icon: const Icon(Icons.arrow_forward_ios_rounded, color: LuxuryColors.textSecondary, size: 14.0),
                      style: LuxuryTheme.headlineStyle(size: 14.0, color: LuxuryColors.accentGold),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          state.updateBaseCurrency(newValue);
                        }
                      },
                      items: <String>['USD', 'EUR', 'GBP', 'PKR']
                          .map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const Divider(color: LuxuryColors.borderGray, height: 1.0),

                // Export Ledger
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
                  leading: const Icon(Icons.receipt_long_outlined, color: LuxuryColors.accentGold),
                  title: Text(
                    'Export Ledger',
                    style: LuxuryTheme.bodyStyle(size: 14.0),
                  ),
                  subtitle: Text(
                    'Download raw portfolio data',
                    style: LuxuryTheme.labelStyle(size: 11.0),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () => _simulateExport(context, 'CSV'),
                        style: TextButton.styleFrom(foregroundColor: LuxuryColors.accentGold),
                        child: Text('CSV', style: LuxuryTheme.headlineStyle(size: 12.0, color: LuxuryColors.accentGold)),
                      ),
                      const VerticalDivider(color: LuxuryColors.borderGray, width: 8.0),
                      TextButton(
                        onPressed: () => _simulateExport(context, 'PDF'),
                        style: TextButton.styleFrom(foregroundColor: LuxuryColors.accentGold),
                        child: Text('PDF', style: LuxuryTheme.headlineStyle(size: 12.0, color: LuxuryColors.accentGold)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ),
          ),
          const SizedBox(height: 24.0),
        ],
      ),
    );
  }

  Widget _buildLegendDot(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 6.0,
          height: 6.0,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8.0),
        Text(
          label,
          style: LuxuryTheme.labelStyle(size: 11.0),
        ),
      ],
    );
  }
}

class _RiskWaveChartPainter extends CustomPainter {
  const _RiskWaveChartPainter();

  // Normalized series (0 = bottom, 1 = top). Portfolio outperforms benchmark.
  static const List<double> _returns = [0.30, 0.42, 0.38, 0.55, 0.62, 0.58, 0.74, 0.88];
  static const List<double> _benchmark = [0.34, 0.40, 0.46, 0.44, 0.52, 0.50, 0.56, 0.60];

  @override
  void paint(Canvas canvas, Size size) {
    const double padY = 10.0;
    final double usableH = size.height - padY * 2;

    // 1. Faint horizontal gridlines
    final gridPaint = Paint()
      ..color = LuxuryColors.borderGray.withOpacity(0.6)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 4; i++) {
      final y = padY + usableH * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    Offset pointAt(List<double> data, int i) {
      final x = size.width * (i / (data.length - 1));
      final y = padY + (1.0 - data[i]) * usableH;
      return Offset(x, y);
    }

    Path smoothPath(List<double> data) {
      final path = Path();
      final first = pointAt(data, 0);
      path.moveTo(first.dx, first.dy);
      for (int i = 1; i < data.length; i++) {
        final prev = pointAt(data, i - 1);
        final curr = pointAt(data, i);
        final midX = (prev.dx + curr.dx) / 2;
        path.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
      }
      return path;
    }

    // 2. Benchmark line (gold, behind)
    final benchPath = smoothPath(_benchmark);
    canvas.drawPath(
      benchPath,
      Paint()
        ..color = LuxuryColors.accentGold.withOpacity(0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // 3. Returns line with gradient area fill (emerald, in front)
    final returnsPath = smoothPath(_returns);
    final fillPath = Path.from(returnsPath)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            LuxuryColors.trendUp.withOpacity(0.28),
            LuxuryColors.trendUp.withOpacity(0.02),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
    canvas.drawPath(
      returnsPath,
      Paint()
        ..color = LuxuryColors.trendUp
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // 4. End-point dots
    final endReturns = pointAt(_returns, _returns.length - 1);
    final endBench = pointAt(_benchmark, _benchmark.length - 1);
    canvas.drawCircle(endBench, 3.0, Paint()..color = LuxuryColors.accentGold);
    canvas.drawCircle(endReturns, 5.0, Paint()..color = LuxuryColors.trendUp.withOpacity(0.25));
    canvas.drawCircle(endReturns, 3.2, Paint()..color = LuxuryColors.trendUp);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ExportDialog extends StatefulWidget {
  final String type;

  const _ExportDialog({required this.type});

  @override
  State<_ExportDialog> createState() => _ExportDialogState();
}

class _ExportDialogState extends State<_ExportDialog> {
  double _progress = 0.0;
  String _message = 'Compiling ledger database...';

  @override
  void initState() {
    super.initState();
    _simulateProgress();
  }

  void _simulateProgress() {
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() {
          _progress = 0.4;
          _message = 'Generating signature digests...';
        });
      }
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) {
          setState(() {
            _progress = 0.85;
            _message = 'Packaging secure ${widget.type} archive...';
          });
        }
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            setState(() {
              _progress = 1.0;
              _message = 'Export Complete';
            });
            Future.delayed(const Duration(milliseconds: 600), () {
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: LuxuryColors.cardBg,
                    content: Row(
                      children: [
                        const Icon(Icons.download_done_rounded, color: LuxuryColors.trendUp),
                        const SizedBox(width: 10),
                        Text('FinGlow-ledger.${widget.type.toLowerCase()} saved to device.', style: LuxuryTheme.bodyStyle()),
                      ],
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            });
          }
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: LuxuryColors.cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
        side: const BorderSide(color: LuxuryColors.borderGray, width: 1.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Secure Export (${widget.type})',
              style: LuxuryTheme.headlineStyle(size: 16.0),
            ),
            const SizedBox(height: 24.0),
            ClipRRect(
              borderRadius: BorderRadius.circular(4.0),
              child: LinearProgressIndicator(
                value: _progress,
                minHeight: 6.0,
                backgroundColor: LuxuryColors.surfaceAlt,
                valueColor: const AlwaysStoppedAnimation<Color>(LuxuryColors.accentGold),
              ),
            ),
            const SizedBox(height: 16.0),
            Text(
              _message,
              style: LuxuryTheme.labelStyle(size: 12.0),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
