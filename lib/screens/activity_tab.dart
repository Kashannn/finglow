import 'package:flutter/material.dart';
import '../theme/luxury_theme.dart';
import '../state/portfolio_state.dart';
import '../models/asset.dart';
import '../widgets/asset_logo.dart';
import 'chart_screen.dart';

class ActivityTab extends StatefulWidget {
  const ActivityTab({super.key});

  @override
  State<ActivityTab> createState() => _ActivityTabState();
}

class _ActivityTabState extends State<ActivityTab> {
  String _historyFilter = 'All'; // 'All' | 'Buys' | 'Sells'

  // Finance-themed banner image (degrades gracefully to a gradient).
  static const String _bannerUrl =
      'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?auto=format&fit=crop&w=1080&q=80';

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  Asset? _assetFor(PortfolioState state, String symbol) {
    final i = state.assets.indexWhere((a) => a.symbol == symbol);
    return i == -1 ? null : state.assets[i];
  }

  @override
  Widget build(BuildContext context) {
    final state = PortfolioProvider.of(context);
    final txns = state.transactions;

    // Investment summary metrics
    final int totalTrades = txns.length;
    final int buyCount = txns.where((t) => t.isBuy).length;
    final int sellCount = txns.where((t) => !t.isBuy).length;
    final double investedVolume =
        txns.where((t) => t.isBuy).fold(0.0, (sum, t) => sum + t.amount * t.price);

    // Current holdings (excluding zero balances), sorted by value desc
    final List<_Holding> holdings = [];
    state.holdings.forEach((symbol, qty) {
      if (qty <= 0) return;
      if (symbol == 'USD_CASH') {
        holdings.add(_Holding(symbol: symbol, qty: qty, valueUsd: qty));
      } else {
        final asset = _assetFor(state, symbol);
        if (asset != null) {
          holdings.add(_Holding(symbol: symbol, qty: qty, valueUsd: asset.price * qty));
        }
      }
    });
    holdings.sort((a, b) => b.valueUsd.compareTo(a.valueUsd));

    // Filtered transaction history
    final filteredTxns = txns.where((t) {
      if (_historyFilter == 'Buys') return t.isBuy;
      if (_historyFilter == 'Sells') return !t.isBuy;
      return true;
    }).toList();

    return SafeArea(
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 28.0),
        children: [
          Text('Activity', style: LuxuryTheme.headlineStyle(size: 28.0)),
          const SizedBox(height: 4.0),
          Text(
            'Your investment records & history',
            style: LuxuryTheme.labelStyle(size: 13.0),
          ),
          const SizedBox(height: 18.0),

          // Banner image hero
          _buildBanner(state, investedVolume, totalTrades),
          const SizedBox(height: 22.0),

          // Summary stat grid
          Row(
            children: [
              Expanded(child: _statCard(Icons.swap_horiz_rounded, 'Trades', '$totalTrades', LuxuryColors.accentGold)),
              const SizedBox(width: 12.0),
              Expanded(child: _statCard(Icons.arrow_downward_rounded, 'Buys', '$buyCount', LuxuryColors.trendUp)),
              const SizedBox(width: 12.0),
              Expanded(child: _statCard(Icons.arrow_upward_rounded, 'Sells', '$sellCount', LuxuryColors.trendDown)),
            ],
          ),
          const SizedBox(height: 28.0),

          // Holdings section
          Text('Your Holdings', style: LuxuryTheme.headlineStyle(size: 18.0)),
          const SizedBox(height: 12.0),
          ...holdings.map((h) => _buildHoldingRow(context, state, h)),
          const SizedBox(height: 28.0),

          // Transaction history header + filter
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Transaction History', style: LuxuryTheme.headlineStyle(size: 18.0)),
              Text('${filteredTxns.length} records', style: LuxuryTheme.labelStyle(size: 11.0)),
            ],
          ),
          const SizedBox(height: 12.0),
          Row(
            children: ['All', 'Buys', 'Sells'].map((f) {
              final selected = _historyFilter == f;
              return Padding(
                padding: const EdgeInsets.only(right: 10.0),
                child: GestureDetector(
                  onTap: () => setState(() => _historyFilter = f),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8.0),
                    decoration: BoxDecoration(
                      color: selected ? LuxuryColors.accentGold : LuxuryColors.cardBg,
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(
                        color: selected ? LuxuryColors.accentGold : LuxuryColors.borderGray,
                      ),
                      boxShadow: selected ? null : LuxuryShadows.soft,
                    ),
                    child: Text(
                      f,
                      style: LuxuryTheme.headlineStyle(
                        size: 12.0,
                        color: selected ? LuxuryColors.onAccent : LuxuryColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14.0),

          if (filteredTxns.isEmpty)
            _buildEmptyHistory()
          else
            ...filteredTxns.map((tx) => _buildTxnRow(state, tx)),
        ],
      ),
    );
  }

  Widget _buildBanner(PortfolioState state, double investedVolume, int trades) {
    return Container(
      height: 168,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.0),
        boxShadow: LuxuryShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background image with gradient fallback
          Image.network(
            _bannerUrl,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) =>
                progress == null ? child : _bannerFallback(),
            errorBuilder: (context, error, stack) => _bannerFallback(),
          ),
          // Dark scrim for text legibility
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  Colors.black.withOpacity(0.25),
                  Colors.black.withOpacity(0.72),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                      decoration: BoxDecoration(
                        color: LuxuryColors.accentGoldBright.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Text('PORTFOLIO',
                          style: LuxuryTheme.labelStyle(
                              size: 10.0, weight: FontWeight.bold, color: LuxuryColors.onAccent)),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Invested Volume',
                        style: LuxuryTheme.labelStyle(size: 11.0, color: Colors.white70)),
                    const SizedBox(height: 4.0),
                    Text(
                      state.formatValue(investedVolume),
                      style: LuxuryTheme.headlineStyle(size: 26.0, color: Colors.white),
                    ),
                    const SizedBox(height: 2.0),
                    Text('Across $trades recorded trades',
                        style: LuxuryTheme.labelStyle(size: 11.0, color: Colors.white60)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bannerFallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A2235), Color(0xFF2E2312)],
        ),
      ),
    );
  }

  Widget _statCard(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0),
      decoration: BoxDecoration(
        color: LuxuryColors.cardBg,
        borderRadius: BorderRadius.circular(18.0),
        border: Border.all(color: LuxuryColors.borderGray),
        boxShadow: LuxuryShadows.soft,
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 18.0),
          ),
          const SizedBox(height: 10.0),
          Text(value, style: LuxuryTheme.dataStyle(size: 18.0)),
          const SizedBox(height: 2.0),
          Text(label, style: LuxuryTheme.labelStyle(size: 11.0)),
        ],
      ),
    );
  }

  Widget _buildHoldingRow(BuildContext context, PortfolioState state, _Holding h) {
    final asset = _assetFor(state, h.symbol);
    final isCash = h.symbol == 'USD_CASH';
    final total = state.totalBalanceUsd;
    final pct = total > 0 ? (h.valueUsd / total) * 100 : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: LuxuryColors.cardBg,
        borderRadius: BorderRadius.circular(18.0),
        border: Border.all(color: LuxuryColors.borderGray),
        boxShadow: LuxuryShadows.soft,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18.0),
          onTap: asset == null || isCash
              ? null
              : () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ChartScreen(asset: asset)),
                  ),
          child: Row(
            children: [
              if (asset != null)
                AssetLogo(asset: asset, size: 42.0)
              else
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(color: LuxuryColors.surfaceAlt, shape: BoxShape.circle),
                  child: const Icon(Icons.account_balance_wallet_rounded, color: LuxuryColors.trendUp, size: 20.0),
                ),
              const SizedBox(width: 12.0),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(isCash ? 'Cash' : h.symbol, style: LuxuryTheme.tickerStyle(size: 15.0)),
                  const SizedBox(height: 2.0),
                  Text(
                    isCash
                        ? 'Reserve balance'
                        : '${_trimQty(h.qty)} ${h.symbol} • ${asset?.name ?? ''}',
                    style: LuxuryTheme.labelStyle(size: 11.0),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(state.formatValue(h.valueUsd), style: LuxuryTheme.dataStyle(size: 14.0)),
                  const SizedBox(height: 2.0),
                  Text('${pct.toStringAsFixed(1)}%',
                      style: LuxuryTheme.dataStyle(size: 11.0, color: LuxuryColors.textSecondary)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTxnRow(PortfolioState state, TransactionItem tx) {
    final asset = _assetFor(state, tx.symbol);
    final isBuy = tx.isBuy;
    final color = isBuy ? LuxuryColors.trendUp : LuxuryColors.trendDown;

    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        gradient: LuxuryGradients.cardMesh,
        borderRadius: BorderRadius.circular(18.0),
        border: Border.all(color: LuxuryColors.borderGray),
        boxShadow: LuxuryShadows.soft,
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              if (asset != null)
                AssetLogo(asset: asset, size: 42.0)
              else
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(color: LuxuryColors.surfaceAlt, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Text(tx.symbol.substring(0, tx.symbol.length > 3 ? 3 : tx.symbol.length),
                      style: LuxuryTheme.tickerStyle(size: 11.0)),
                ),
              // Buy/Sell direction badge
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: LuxuryColors.cardBg, width: 1.5),
                ),
                child: Icon(
                  isBuy ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                  color: Colors.white,
                  size: 9.0,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${isBuy ? 'Bought' : 'Sold'} ${tx.symbol}',
                  style: LuxuryTheme.headlineStyle(size: 14.0)),
              const SizedBox(height: 2.0),
              Text(
                '${_months[tx.date.month - 1]} ${tx.date.day}, ${tx.date.year}',
                style: LuxuryTheme.labelStyle(size: 11.0),
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${isBuy ? '+' : '-'}${_trimQty(tx.amount)} ${tx.symbol}',
                  style: LuxuryTheme.dataStyle(size: 13.0, color: color)),
              const SizedBox(height: 2.0),
              Text(state.formatValue(tx.amount * tx.price),
                  style: LuxuryTheme.labelStyle(size: 11.0)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyHistory() {
    return Container(
      padding: const EdgeInsets.all(28.0),
      decoration: BoxDecoration(
        color: LuxuryColors.cardBg,
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: LuxuryColors.borderGray),
        boxShadow: LuxuryShadows.soft,
      ),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.receipt_long_outlined, size: 40.0, color: LuxuryColors.textSecondary.withOpacity(0.5)),
            const SizedBox(height: 10.0),
            Text('No transactions yet', style: LuxuryTheme.bodyStyle(size: 14.0, color: LuxuryColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  String _trimQty(double v) {
    // Show up to 4 decimals but strip trailing zeros.
    String s = v.toStringAsFixed(4);
    if (s.contains('.')) {
      s = s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return s;
  }
}

class _Holding {
  final String symbol;
  final double qty;
  final double valueUsd;

  _Holding({required this.symbol, required this.qty, required this.valueUsd});
}
