import 'package:flutter/material.dart';
import '../theme/luxury_theme.dart';

class CustomNumericKeypad extends StatelessWidget {
  final Function(String) onKeyPress;

  const CustomNumericKeypad({
    super.key,
    required this.onKeyPress,
  });

  Widget _buildKey(BuildContext context, String value, {bool isIcon = false, IconData? icon}) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4.0),
        height: 64.0,
        child: OutlinedButton(
          onPressed: () => onKeyPress(value),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: LuxuryColors.borderGray, width: 1.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.0),
            ),
            backgroundColor: LuxuryColors.surfaceAlt,
            foregroundColor: LuxuryColors.textPrimary,
            splashFactory: InkRipple.splashFactory,
          ),
          child: isIcon && icon != null
              ? Icon(icon, color: LuxuryColors.accentGold, size: 20.0)
              : Text(
                  value,
                  style: LuxuryTheme.headlineStyle(size: 22.0, color: LuxuryColors.textPrimary),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            _buildKey(context, '1'),
            _buildKey(context, '2'),
            _buildKey(context, '3'),
          ],
        ),
        Row(
          children: [
            _buildKey(context, '4'),
            _buildKey(context, '5'),
            _buildKey(context, '6'),
          ],
        ),
        Row(
          children: [
            _buildKey(context, '7'),
            _buildKey(context, '8'),
            _buildKey(context, '9'),
          ],
        ),
        Row(
          children: [
            _buildKey(context, '.'),
            _buildKey(context, '0'),
            _buildKey(context, 'backspace', isIcon: true, icon: Icons.backspace_outlined),
          ],
        ),
      ],
    );
  }
}
