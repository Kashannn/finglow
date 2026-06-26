import 'dart:math';
import 'package:flutter/material.dart';
import '../models/asset.dart';
import '../theme/luxury_theme.dart';

/// Brand styling for a known asset: gradient colors + a display glyph or icon.
class _Brand {
  final Color c1;
  final Color c2;
  final String? glyph; // short mark (e.g. ₿). Null -> use ticker text.
  final IconData? icon;
  const _Brand(this.c1, this.c2, {this.glyph, this.icon});
}

const Map<String, _Brand> _brands = {
  // Crypto — authentic brand colors with recognizable glyphs
  'BTC': _Brand(Color(0xFFF7931A), Color(0xFFFFB861), glyph: '₿'),
  'ETH': _Brand(Color(0xFF627EEA), Color(0xFF8FA4F3), glyph: 'Ξ'),
  'SOL': _Brand(Color(0xFF9945FF), Color(0xFF14F195), glyph: '◎'),
  // Equities — brand colors with ticker text
  'AAPL': _Brand(Color(0xFF1D1D1F), Color(0xFF4A4A4F)),
  'TSLA': _Brand(Color(0xFFE82127), Color(0xFFFF5A5F)),
  'NVDA': _Brand(Color(0xFF76B900), Color(0xFF9FE021)),
  // Other classes
  'LNDN': _Brand(Color(0xFF8B5CF6), Color(0xFFB28DFF), icon: Icons.apartment_rounded),
  'USD_CASH': _Brand(Color(0xFF059669), Color(0xFF34D399), icon: Icons.account_balance_wallet_rounded),
};

/// A circular asset logo rendered fully offline with authentic brand colors,
/// so it always displays regardless of network connectivity.
class AssetLogo extends StatelessWidget {
  final Asset asset;
  final double size;

  const AssetLogo({super.key, required this.asset, this.size = 44.0});

  @override
  Widget build(BuildContext context) {
    final brand = _brands[asset.symbol];

    // Fallback brand for any unknown symbol, keyed off category.
    final _Brand b = brand ??
        (asset.category == AssetCategory.crypto
            ? const _Brand(Color(0xFFB7891B), Color(0xFFE6C667))
            : const _Brand(Color(0xFF334155), Color(0xFF64748B)));

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [b.c1, b.c2],
        ),
        boxShadow: [
          BoxShadow(
            color: b.c1.withOpacity(0.35),
            blurRadius: size * 0.18,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: _mark(b),
    );
  }

  Widget _mark(_Brand b) {
    if (b.icon != null) {
      return Icon(b.icon, color: Colors.white, size: size * 0.5);
    }
    if (b.glyph != null) {
      return Text(
        b.glyph!,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.5,
          fontWeight: FontWeight.w700,
          height: 1.0,
        ),
      );
    }
    // Ticker text for equities (first 1-2 chars keeps it logo-like)
    final ticker = asset.symbol.substring(0, min(asset.symbol.length, 2));
    return Text(
      ticker,
      style: LuxuryTheme.tickerStyle(
        size: size * 0.32,
        color: Colors.white,
      ),
    );
  }
}
