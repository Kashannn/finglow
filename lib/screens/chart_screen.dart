import 'package:flutter/material.dart';
import '../models/asset.dart';
import '../theme/luxury_theme.dart';
import '../state/portfolio_state.dart';
import '../widgets/matrix_grid_background.dart';
import '../widgets/interactive_financial_chart.dart';
import '../widgets/asset_logo.dart';
import 'add_transaction_sheet.dart';

class ChartScreen extends StatefulWidget {
  final Asset asset;

  const ChartScreen({super.key, required this.asset});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  String _selectedTimeline = 'ALL';
  final List<String> _timelines = ['1D', '1W', '1M', '1Y', 'ALL'];

  // Helper to slice historical points based on selected timeline
  List<ChartPoint> _getPointsForTimeline() {
    final allPoints = widget.asset.history;
    if (allPoints.isEmpty) return [];

    switch (_selectedTimeline) {
      case '1D':
        return allPoints.skip(allPoints.length - 6).toList();
      case '1W':
        return allPoints.skip(allPoints.length - 10).toList();
      case '1M':
        return allPoints.skip(allPoints.length - 15).toList();
      case '1Y':
        return allPoints.skip(allPoints.length - 22).toList();
      case 'ALL':
      default:
        return allPoints;
    }
  }

  void _showAddTransactionSheet(BuildContext context, bool isBuy) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (context) {
        return AddTransactionSheet(
          preselectedSymbol: widget.asset.symbol,
          preselectedIsBuy: isBuy,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = PortfolioProvider.of(context);
    final points = _getPointsForTimeline();

    // Derived statistics
    final double openPrice = widget.asset.price * 0.993;
    final double highPrice = widget.asset.price * 1.018;
    final double lowPrice = widget.asset.price * 0.985;
    
    // Volume representation
    String volumeStr = '52.4M';
    if (widget.asset.category == AssetCategory.crypto) {
      if (widget.asset.symbol == 'BTC') volumeStr = '34.8B';
      else if (widget.asset.symbol == 'ETH') volumeStr = '18.1B';
      else volumeStr = '2.4B';
    } else if (widget.asset.category == AssetCategory.realEstate) {
      volumeStr = '12';
    } else if (widget.asset.symbol == 'TSLA') {
      volumeStr = '88.2M';
    } else if (widget.asset.symbol == 'NVDA') {
      volumeStr = '42.6M';
    }

    return Scaffold(
      body: MatrixGridBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Navigation / Title bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: LuxuryColors.textPrimary),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Text(
                      'Market Details',
                      style: LuxuryTheme.headlineStyle(size: 16.0),
                    ),
                    IconButton(
                      icon: Icon(
                        state.isInWatchlist(widget.asset.symbol)
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: state.isInWatchlist(widget.asset.symbol)
                            ? LuxuryColors.accentGold
                            : LuxuryColors.textSecondary,
                      ),
                      onPressed: () {
                        state.toggleWatchlist(widget.asset.symbol);
                        final added = state.isInWatchlist(widget.asset.symbol);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: LuxuryColors.cardBg,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.0),
                              side: const BorderSide(color: LuxuryColors.borderGray),
                            ),
                            content: Row(
                              children: [
                                Icon(
                                  added ? Icons.star_rounded : Icons.star_outline_rounded,
                                  color: LuxuryColors.accentGold,
                                  size: 18.0,
                                ),
                                const SizedBox(width: 10.0),
                                Text(
                                  added
                                      ? '${widget.asset.symbol} added to watchlist'
                                      : '${widget.asset.symbol} removed from watchlist',
                                  style: LuxuryTheme.bodyStyle(color: LuxuryColors.textPrimary),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Asset Header Panel
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          AssetLogo(asset: widget.asset, size: 48.0),
                          const SizedBox(width: 14.0),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.asset.symbol,
                                  style: LuxuryTheme.headlineStyle(size: 32.0),
                                ),
                                const SizedBox(height: 4.0),
                                Text(
                                  widget.asset.name,
                                  style: LuxuryTheme.labelStyle(size: 14.0),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12.0),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          state.formatValue(widget.asset.price / state.currencyRate),
                          style: LuxuryTheme.dataStyle(size: 28.0),
                        ),
                        const SizedBox(height: 4.0),
                        Row(
                          children: [
                            Icon(
                              widget.asset.isUp ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                              color: widget.asset.isUp ? LuxuryColors.trendUp : LuxuryColors.trendDown,
                              size: 14.0,
                            ),
                            const SizedBox(width: 4.0),
                            Text(
                              '${widget.asset.isUp ? '+' : ''}${widget.asset.change24h.toStringAsFixed(2)}%',
                              style: LuxuryTheme.dataStyle(
                                size: 13.0,
                                color: widget.asset.isUp ? LuxuryColors.trendUp : LuxuryColors.trendDown,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Interactive Chart Area
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.only(top: 24.0, bottom: 8.0),
                  child: InteractiveFinancialChart(
                    points: points,
                    isUp: widget.asset.isUp,
                    currencySymbol: state.currencySymbol,
                  ),
                ),
              ),

              // Timeline Selector Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _timelines.map((timeline) {
                    final isSelected = _selectedTimeline == timeline;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedTimeline = timeline;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                        decoration: BoxDecoration(
                          color: isSelected ? LuxuryColors.accentGold.withOpacity(0.08) : Colors.transparent,
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(
                            color: isSelected ? LuxuryColors.accentGold : Colors.transparent,
                            width: 1.0,
                          ),
                        ),
                        child: Text(
                          timeline,
                          style: LuxuryTheme.headlineStyle(
                            size: 13.0,
                            color: isSelected ? LuxuryColors.accentGold : LuxuryColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Stats Grid (2x2 Panel)
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12.0,
                    crossAxisSpacing: 12.0,
                    childAspectRatio: 2.2,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildStatCard('Open', state.formatValue(openPrice / state.currencyRate)),
                      _buildStatCard('Volume', volumeStr),
                      _buildStatCard('24h High', state.formatValue(highPrice / state.currencyRate)),
                      _buildStatCard('24h Low', state.formatValue(lowPrice / state.currencyRate)),
                    ],
                  ),
                ),
              ),

              // Action Buttons Row (Buy & Sell Capsule Buttons)
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    // Sell Button
                    Expanded(
                      child: SizedBox(
                        height: 56.0,
                        child: OutlinedButton(
                          onPressed: () => _showAddTransactionSheet(context, false),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: LuxuryColors.trendDown, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28.0),
                            ),
                            backgroundColor: LuxuryColors.trendDown.withOpacity(0.04),
                            foregroundColor: LuxuryColors.trendDown,
                          ),
                          child: Text(
                            'Sell',
                            style: LuxuryTheme.headlineStyle(size: 16.0, color: LuxuryColors.trendDown),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16.0),
                    // Buy Button
                    Expanded(
                      child: SizedBox(
                        height: 56.0,
                        child: ElevatedButton(
                          onPressed: () => _showAddTransactionSheet(context, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: LuxuryColors.trendUp,
                            foregroundColor: LuxuryColors.primaryBg,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28.0),
                            ),
                            elevation: 4.0,
                            shadowColor: LuxuryColors.trendUp.withOpacity(0.3),
                          ),
                          child: Text(
                            'Buy',
                            style: LuxuryTheme.headlineStyle(size: 16.0, color: LuxuryColors.primaryBg),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: LuxuryColors.cardBg.withOpacity(0.8),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: LuxuryColors.borderGray, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: LuxuryTheme.labelStyle(size: 11.0),
          ),
          const SizedBox(height: 4.0),
          Text(
            value,
            style: LuxuryTheme.dataStyle(size: 15.0),
          ),
        ],
      ),
    );
  }
}
