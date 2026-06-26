import 'package:flutter/material.dart';
import '../theme/luxury_theme.dart';
import '../state/portfolio_state.dart';
import '../models/asset.dart';
import '../widgets/portfolio_allocation_gauge.dart';
import '../widgets/mini_sparkline.dart';
import '../widgets/asset_logo.dart';
import 'chart_screen.dart';
import 'add_transaction_sheet.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  void _showAddTransactionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // Required to show custom card shape
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (context) {
        return const AddTransactionSheet();
      },
    );
  }

  void _showTradeSheet(BuildContext context, bool isBuy) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (context) => AddTransactionSheet(preselectedIsBuy: isBuy),
    );
  }

  void _showInsight(BuildContext context, PortfolioState state) {
    // Surface the day's best & worst movers among held assets.
    final held = state.assets
        .where((a) => (state.holdings[a.symbol] ?? 0) > 0 && a.category != AssetCategory.cash)
        .toList()
      ..sort((a, b) => b.change24h.compareTo(a.change24h));
    if (held.isEmpty) return;
    final best = held.first;
    final worst = held.last;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: LuxuryColors.cardBg,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
          side: const BorderSide(color: LuxuryColors.borderGray),
        ),
        content: Text(
          'Top mover: ${best.symbol} ${best.change24h >= 0 ? '+' : ''}${best.change24h.toStringAsFixed(2)}%   •   '
          'Laggard: ${worst.symbol} ${worst.change24h.toStringAsFixed(2)}%',
          style: LuxuryTheme.bodyStyle(size: 12.5, color: LuxuryColors.textPrimary),
        ),
      ),
    );
  }

  Widget _quickAction(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            Container(
              height: 58.0,
              margin: const EdgeInsets.symmetric(horizontal: 6.0),
              decoration: BoxDecoration(
                color: LuxuryColors.cardBg,
                borderRadius: BorderRadius.circular(18.0),
                border: Border.all(color: LuxuryColors.borderGray),
                boxShadow: LuxuryShadows.soft,
              ),
              child: Center(
                child: Container(
                  width: 38.0,
                  height: 38.0,
                  decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
                  child: Icon(icon, color: color, size: 20.0),
                ),
              ),
            ),
            const SizedBox(height: 8.0),
            Text(label, style: LuxuryTheme.labelStyle(size: 11.0, color: LuxuryColors.textPrimary)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = PortfolioProvider.of(context);

    // Dynamic watchlist from state
    final watchlistAssets = state.watchlistAssets;

    // 24h change mock values
    const trendText = '+\$3,420.12 (+2.82%)';

    return SafeArea(
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  // User avatar (gold gradient monogram — always renders)
                  Container(
                    width: 46.0,
                    height: 46.0,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LuxuryGradients.goldButton,
                      boxShadow: [
                        BoxShadow(
                          color: LuxuryColors.accentGold.withOpacity(0.35),
                          blurRadius: 12.0,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text('KA',
                        style: LuxuryTheme.headlineStyle(size: 16.0, color: LuxuryColors.onAccent)),
                  ),
                  const SizedBox(width: 12.0),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good morning,',
                        style: LuxuryTheme.bodyStyle(size: 13.0, color: LuxuryColors.textSecondary),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        'Kashan',
                        style: LuxuryTheme.headlineStyle(size: 22.0),
                      ),
                    ],
                  ),
                ],
              ),
              // Notification Bell with Gold indicator
              Stack(
                alignment: Alignment.topRight,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined, color: LuxuryColors.textPrimary, size: 26.0),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: LuxuryColors.cardBg,
                          content: Text(
                            'Premium notifications active.',
                            style: LuxuryTheme.bodyStyle(color: LuxuryColors.accentGold),
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                  Positioned(
                    right: 12.0,
                    top: 12.0,
                    child: Container(
                      width: 8.0,
                      height: 8.0,
                      decoration: const BoxDecoration(
                        color: LuxuryColors.accentGold,
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
          const SizedBox(height: 24.0),

          // Hero Net Worth Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              gradient: LuxuryGradients.goldMesh,
              borderRadius: BorderRadius.circular(24.0),
              border: Border.all(color: LuxuryColors.accentGold.withOpacity(0.25), width: 1.0),
              boxShadow: [
                BoxShadow(
                  color: LuxuryColors.accentGold.withOpacity(0.18),
                  blurRadius: 28.0,
                  offset: const Offset(0, 10),
                ),
                ...LuxuryShadows.card,
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32.0,
                  height: 3.0,
                  decoration: BoxDecoration(
                    color: LuxuryColors.accentGold,
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
                const SizedBox(height: 16.0),
                Text(
                  'TOTAL NET WORTH',
                  style: LuxuryTheme.labelStyle(size: 11.0, weight: FontWeight.bold),
                ),
                const SizedBox(height: 8.0),
                Text(
                  state.formatValue(state.totalBalanceUsd),
                  style: LuxuryTheme.headlineStyle(size: 36.0, color: LuxuryColors.textPrimary),
                ),
                const SizedBox(height: 8.0),
                // 24h Trend Badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                      decoration: BoxDecoration(
                        color: LuxuryColors.trendUp.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: LuxuryColors.trendUp.withOpacity(0.3), width: 0.5),
                        boxShadow: [
                          BoxShadow(
                            color: LuxuryColors.trendUp.withOpacity(0.08),
                            blurRadius: 8.0,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.arrow_upward_rounded, color: LuxuryColors.trendUp, size: 14.0),
                          const SizedBox(width: 4.0),
                          Text(
                            trendText,
                            style: LuxuryTheme.dataStyle(size: 12.0, color: LuxuryColors.trendUp),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    Text(
                      'vs yesterday',
                      style: LuxuryTheme.labelStyle(size: 11.0),
                    )
                  ],
                ),
                const SizedBox(height: 24.0),
                
                // Direct Add Transaction Action Button inside hero card
                Container(
                  width: double.infinity,
                  height: 48.0,
                  decoration: BoxDecoration(
                    gradient: LuxuryGradients.goldButton,
                    borderRadius: BorderRadius.circular(24.0),
                    boxShadow: [
                      BoxShadow(
                        color: LuxuryColors.accentGold.withOpacity(0.18),
                        blurRadius: 12.0,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _showAddTransactionSheet(context),
                      borderRadius: BorderRadius.circular(24.0),
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add_circle_outline, size: 18.0, color: LuxuryColors.onAccent),
                            const SizedBox(width: 8.0),
                            Text(
                              'Add Transaction',
                              style: LuxuryTheme.headlineStyle(size: 14.0, color: LuxuryColors.onAccent),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 20.0),

          // Quick Actions Row (fintech-style)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _quickAction(context, Icons.add_rounded, 'Buy', LuxuryColors.trendUp,
                  () => _showTradeSheet(context, true)),
              _quickAction(context, Icons.remove_rounded, 'Sell', LuxuryColors.trendDown,
                  () => _showTradeSheet(context, false)),
              _quickAction(context, Icons.swap_horiz_rounded, 'Trade', LuxuryColors.accentGold,
                  () => _showAddTransactionSheet(context)),
              _quickAction(context, Icons.pie_chart_outline_rounded, 'Stats', const Color(0xFF8B5CF6),
                  () => _showInsight(context, state)),
            ],
          ),
          const SizedBox(height: 26.0),

          // Allocation Ring Card
          Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              gradient: LuxuryGradients.cardMesh,
              borderRadius: BorderRadius.circular(24.0),
              border: Border.all(color: LuxuryColors.borderGray, width: 1.0),
              boxShadow: LuxuryShadows.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ASSET ALLOCATION',
                  style: LuxuryTheme.labelStyle(size: 11.0, weight: FontWeight.bold),
                ),
                const SizedBox(height: 16.0),
                Row(
                  children: [
                    // Allocation Pie Ring Widget
                    SizedBox(
                      width: 130,
                      height: 130,
                      child: PortfolioAllocationGauge(
                        cryptoPct: state.cryptoPercentage,
                        stocksPct: state.stocksPercentage,
                        cashPct: state.cashPercentage,
                        realEstatePct: state.realEstatePercentage,
                      ),
                    ),
                    const SizedBox(width: 24.0),
                    // Allocation Legend items
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLegendItem('Crypto', state.cryptoPercentage, LuxuryColors.accentGold),
                          const SizedBox(height: 12.0),
                          _buildLegendItem('Stocks', state.stocksPercentage, LuxuryColors.trendUp),
                          const SizedBox(height: 12.0),
                          _buildLegendItem('Cash', state.cashPercentage, LuxuryColors.textSecondary),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 28.0),

          // Watchlist Section Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Quick Watchlist',
                style: LuxuryTheme.headlineStyle(size: 18.0),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, color: LuxuryColors.textSecondary, size: 14.0),
            ],
          ),
          const SizedBox(height: 12.0),

          // Horizontal Ticker Watchlist List
          SizedBox(
            height: 140,
            child: watchlistAssets.isEmpty
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color: LuxuryColors.cardBg,
                      borderRadius: BorderRadius.circular(20.0),
                      border: Border.all(color: LuxuryColors.borderGray, width: 1.0),
                      boxShadow: LuxuryShadows.soft,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44.0,
                          height: 44.0,
                          decoration: const BoxDecoration(
                            color: LuxuryColors.surfaceAlt,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Icon(Icons.star_outline_rounded, color: LuxuryColors.accentGold),
                        ),
                        const SizedBox(width: 14.0),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('No assets watched yet',
                                  style: LuxuryTheme.headlineStyle(size: 14.0)),
                              const SizedBox(height: 4.0),
                              Text('Star assets in Markets to track them here.',
                                  style: LuxuryTheme.labelStyle(size: 12.0)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: watchlistAssets.length,
              itemBuilder: (context, index) {
                final asset = watchlistAssets[index];

                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ChartScreen(asset: asset),
                      ),
                    );
                  },
                  child: Container(
                    width: 156,
                    margin: const EdgeInsets.only(right: 14.0),
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: LuxuryColors.cardBg,
                      borderRadius: BorderRadius.circular(20.0),
                      border: Border.all(color: LuxuryColors.borderGray, width: 1.0),
                      boxShadow: LuxuryShadows.soft,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AssetLogo(asset: asset, size: 30.0),
                            const SizedBox(width: 8.0),
                            Expanded(
                              child: Text(
                                asset.symbol,
                                style: LuxuryTheme.tickerStyle(size: 14.0),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10.0),
                        Text(
                          asset.name,
                          style: LuxuryTheme.labelStyle(size: 11.0),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2.0),
                        Text(
                          '${asset.change24h >= 0 ? '+' : ''}${asset.change24h.toStringAsFixed(2)}%',
                          style: LuxuryTheme.dataStyle(
                            size: 11.0,
                            color: asset.isUp ? LuxuryColors.trendUp : LuxuryColors.trendDown,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  state.formatValue(asset.price / state.currencyRate),
                                  style: LuxuryTheme.dataStyle(size: 13.0),
                                  maxLines: 1,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6.0),
                            // MiniSparkline Painter
                            MiniSparkline(
                              data: asset.sparkline,
                              isUp: asset.isUp,
                              width: 46,
                              height: 22,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 28.0),

          // Recent Ledger Activity Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ledger Activity',
                style: LuxuryTheme.headlineStyle(size: 18.0),
              ),
              Text(
                'Live Audit',
                style: LuxuryTheme.labelStyle(size: 11.0, color: LuxuryColors.accentGold),
              ),
            ],
          ),
          const SizedBox(height: 12.0),

          // Ledger Column
          state.transactions.isEmpty
              ? Container(
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: LuxuryColors.cardBg,
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(color: LuxuryColors.borderGray),
                  ),
                  child: Center(
                    child: Text(
                      'No ledger activity recorded.',
                      style: LuxuryTheme.bodyStyle(size: 13.0, color: LuxuryColors.textSecondary),
                    ),
                  ),
                )
              : Column(
                  children: state.transactions.map((tx) {
                    final isBuy = tx.isBuy;
                    final displayColor = isBuy ? LuxuryColors.trendUp : LuxuryColors.trendDown;
                    final txIndex = state.assets.indexWhere((a) => a.symbol == tx.symbol);
                    final Asset? txAsset = txIndex == -1 ? null : state.assets[txIndex];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10.0),
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                      decoration: BoxDecoration(
                        gradient: LuxuryGradients.cardMesh,
                        borderRadius: BorderRadius.circular(18.0),
                        border: Border.all(color: LuxuryColors.borderGray, width: 1.0),
                        boxShadow: LuxuryShadows.soft,
                      ),
                      child: Row(
                        children: [
                          Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              if (txAsset != null)
                                AssetLogo(asset: txAsset, size: 40.0)
                              else
                                Container(
                                  width: 40.0,
                                  height: 40.0,
                                  decoration: BoxDecoration(
                                    color: displayColor.withOpacity(0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(tx.symbol.substring(0, tx.symbol.length > 3 ? 3 : tx.symbol.length),
                                      style: LuxuryTheme.tickerStyle(size: 11.0)),
                                ),
                              Container(
                                width: 16.0,
                                height: 16.0,
                                decoration: BoxDecoration(
                                  color: displayColor,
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
                              Text(
                                '${isBuy ? 'Bought' : 'Sold'} ${tx.symbol}',
                                style: LuxuryTheme.headlineStyle(size: 14.0),
                              ),
                              const SizedBox(height: 2.0),
                              Text(
                                '${tx.date.day}/${tx.date.month}/${tx.date.year}',
                                style: LuxuryTheme.labelStyle(size: 11.0),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${isBuy ? '+' : '-'}${tx.amount.toString()} ${tx.symbol}',
                                style: LuxuryTheme.dataStyle(size: 13.0, color: displayColor),
                              ),
                              const SizedBox(height: 2.0),
                              Text(
                                state.formatValue(tx.amount * tx.price),
                                style: LuxuryTheme.labelStyle(size: 11.0),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, double percentage, Color color) {
    return Row(
      children: [
        Container(
          width: 8.0,
          height: 8.0,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8.0),
        Text(
          label,
          style: LuxuryTheme.bodyStyle(size: 13.0, color: LuxuryColors.textPrimary),
        ),
        const Spacer(),
        Text(
          '${percentage.toStringAsFixed(0)}%',
          style: LuxuryTheme.dataStyle(size: 13.0, color: LuxuryColors.textSecondary),
        ),
      ],
    );
  }
}
