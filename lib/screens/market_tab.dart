import 'package:flutter/material.dart';
import '../theme/luxury_theme.dart';
import '../state/portfolio_state.dart';
import '../models/asset.dart';
import '../widgets/mini_sparkline.dart';
import '../widgets/asset_logo.dart';
import 'chart_screen.dart';

enum MarketSort { defaultOrder, gainers, losers, nameAz }

class MarketTab extends StatefulWidget {
  const MarketTab({super.key});

  @override
  State<MarketTab> createState() => _MarketTabState();
}

class _MarketTabState extends State<MarketTab> {
  String _searchQuery = '';
  String _selectedFilter = 'All'; // 'All' | 'Crypto' | 'Stocks' | 'Watchlist'
  MarketSort _sort = MarketSort.defaultOrder;

  final List<String> _filters = ['All', 'Crypto', 'Stocks', 'Watchlist'];

  String get _sortLabel {
    switch (_sort) {
      case MarketSort.gainers:
        return 'Top Gainers';
      case MarketSort.losers:
        return 'Top Losers';
      case MarketSort.nameAz:
        return 'Name (A–Z)';
      case MarketSort.defaultOrder:
        return 'Default';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = PortfolioProvider.of(context);
    final watchlist = state.watchlist;

    // Filter logic
    final List<Asset> filteredAssets = state.assets.where((asset) {
      // 1. Search Query filter
      final matchesSearch = asset.symbol.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          asset.name.toLowerCase().contains(_searchQuery.toLowerCase());
      if (!matchesSearch) return false;

      // 2. Category / Filter Chip filter
      switch (_selectedFilter) {
        case 'Crypto':
          return asset.category == AssetCategory.crypto;
        case 'Stocks':
          return asset.category == AssetCategory.stock;
        case 'Watchlist':
          return watchlist.contains(asset.symbol);
        default:
          return true;
      }
    }).toList();

    // 3. Sorting
    switch (_sort) {
      case MarketSort.gainers:
        filteredAssets.sort((a, b) => b.change24h.compareTo(a.change24h));
        break;
      case MarketSort.losers:
        filteredAssets.sort((a, b) => a.change24h.compareTo(b.change24h));
        break;
      case MarketSort.nameAz:
        filteredAssets.sort((a, b) => a.name.compareTo(b.name));
        break;
      case MarketSort.defaultOrder:
        break;
    }

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Search
          Padding(
            padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Markets',
                  style: LuxuryTheme.headlineStyle(size: 28.0),
                ),
                const SizedBox(height: 16.0),
                // Search Bar
                Container(
                  height: 52.0,
                  decoration: BoxDecoration(
                    color: LuxuryColors.cardBg,
                    borderRadius: BorderRadius.circular(16.0),
                    border: Border.all(color: LuxuryColors.borderGray, width: 1.0),
                    boxShadow: LuxuryShadows.soft,
                  ),
                  child: TextField(
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    style: LuxuryTheme.bodyStyle(size: 15.0),
                    decoration: InputDecoration(
                      hintText: 'Search tickers, assets...',
                      hintStyle: LuxuryTheme.labelStyle(size: 14.0),
                      prefixIcon: const Icon(Icons.search, color: LuxuryColors.textSecondary, size: 20.0),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 15.0),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Horizontal Filter Chips
          SizedBox(
            height: 56.0,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              itemCount: _filters.length,
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = _selectedFilter == filter;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedFilter = filter;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 10.0),
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? LuxuryColors.accentGold : LuxuryColors.cardBg,
                      borderRadius: BorderRadius.circular(18.0),
                      border: Border.all(
                        color: isSelected ? LuxuryColors.accentGold : LuxuryColors.borderGray,
                        width: 1.0,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: LuxuryColors.accentGold.withOpacity(0.25),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              )
                            ]
                          : LuxuryShadows.soft,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (filter == 'Watchlist')
                          Padding(
                            padding: const EdgeInsets.only(right: 6.0),
                            child: Icon(
                              Icons.star_rounded,
                              size: 14.0,
                              color: isSelected ? LuxuryColors.onAccent : LuxuryColors.accentGold,
                            ),
                          ),
                        Text(
                          filter,
                          style: LuxuryTheme.headlineStyle(
                            size: 13.0,
                            color: isSelected ? LuxuryColors.onAccent : LuxuryColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Result count + Sort control
          Padding(
            padding: const EdgeInsets.fromLTRB(20.0, 4.0, 12.0, 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${filteredAssets.length} ${filteredAssets.length == 1 ? 'asset' : 'assets'}',
                  style: LuxuryTheme.labelStyle(size: 12.0),
                ),
                PopupMenuButton<MarketSort>(
                  initialValue: _sort,
                  color: LuxuryColors.cardBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.0),
                    side: const BorderSide(color: LuxuryColors.borderGray),
                  ),
                  onSelected: (value) => setState(() => _sort = value),
                  itemBuilder: (context) => [
                    _sortItem(MarketSort.defaultOrder, 'Default'),
                    _sortItem(MarketSort.gainers, 'Top Gainers'),
                    _sortItem(MarketSort.losers, 'Top Losers'),
                    _sortItem(MarketSort.nameAz, 'Name (A–Z)'),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 7.0),
                    decoration: BoxDecoration(
                      color: LuxuryColors.cardBg,
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: LuxuryColors.borderGray),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.swap_vert_rounded, size: 16.0, color: LuxuryColors.accentGold),
                        const SizedBox(width: 6.0),
                        Text(_sortLabel, style: LuxuryTheme.labelStyle(size: 12.0, color: LuxuryColors.textPrimary)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Ticker List
          Expanded(
            child: filteredAssets.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 4.0, bottom: 24.0),
                    itemCount: filteredAssets.length,
                    itemBuilder: (context, index) {
                      final asset = filteredAssets[index];
                      final isUp = asset.isUp;
                      final trendColor = isUp ? LuxuryColors.trendUp : LuxuryColors.trendDown;
                      final isFav = watchlist.contains(asset.symbol);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12.0),
                        decoration: BoxDecoration(
                          color: LuxuryColors.cardBg,
                          borderRadius: BorderRadius.circular(20.0),
                          border: Border.all(color: LuxuryColors.borderGray, width: 1.0),
                          boxShadow: LuxuryShadows.soft,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Material(
                          color: Colors.transparent,
                          child: ListTile(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ChartScreen(asset: asset),
                              ),
                            );
                          },
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                          // Real asset logo with graceful fallback
                          leading: AssetLogo(asset: asset),
                          // Name Title
                          title: Row(
                            children: [
                              Text(
                                asset.symbol,
                                style: LuxuryTheme.tickerStyle(size: 16.0),
                              ),
                            ],
                          ),
                          subtitle: Text(
                            asset.name,
                            style: LuxuryTheme.labelStyle(size: 12.0),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          titleAlignment: ListTileTitleAlignment.center,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Sparkline
                              MiniSparkline(
                                data: asset.sparkline,
                                isUp: isUp,
                                width: 52,
                                height: 24,
                              ),
                              const SizedBox(width: 12.0),
                              // Price details
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    state.formatValue(asset.price / state.currencyRate),
                                    style: LuxuryTheme.dataStyle(size: 14.0),
                                  ),
                                  const SizedBox(height: 2.0),
                                  Text(
                                    '${isUp ? '+' : ''}${asset.change24h.toStringAsFixed(2)}%',
                                    style: LuxuryTheme.dataStyle(
                                      size: 12.0,
                                      color: trendColor,
                                    ),
                                  ),
                                ],
                              ),
                              // Watchlist star toggle
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.only(left: 4.0),
                                constraints: const BoxConstraints(),
                                icon: Icon(
                                  isFav ? Icons.star_rounded : Icons.star_outline_rounded,
                                  color: isFav ? LuxuryColors.accentGold : LuxuryColors.textSecondary,
                                  size: 20.0,
                                ),
                                onPressed: () {
                                  state.toggleWatchlist(asset.symbol);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    _watchlistSnack(asset.symbol, state.isInWatchlist(asset.symbol)),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<MarketSort> _sortItem(MarketSort value, String label) {
    return PopupMenuItem<MarketSort>(
      value: value,
      child: Row(
        children: [
          Icon(
            _sort == value ? Icons.radio_button_checked : Icons.radio_button_off,
            size: 16.0,
            color: _sort == value ? LuxuryColors.accentGold : LuxuryColors.textSecondary,
          ),
          const SizedBox(width: 10.0),
          Text(label, style: LuxuryTheme.bodyStyle(size: 14.0)),
        ],
      ),
    );
  }

  SnackBar _watchlistSnack(String symbol, bool added) {
    return SnackBar(
      backgroundColor: LuxuryColors.cardBg,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(milliseconds: 1500),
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
            added ? '$symbol added to watchlist' : '$symbol removed from watchlist',
            style: LuxuryTheme.bodyStyle(size: 13.0, color: LuxuryColors.textPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final isWatchlist = _selectedFilter == 'Watchlist';
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isWatchlist ? Icons.star_outline_rounded : Icons.search_off_rounded,
            size: 48.0,
            color: LuxuryColors.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: 12.0),
          Text(
            isWatchlist ? 'Your watchlist is empty' : 'No assets found',
            style: LuxuryTheme.headlineStyle(size: 16.0, color: LuxuryColors.textSecondary),
          ),
          const SizedBox(height: 6.0),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48.0),
            child: Text(
              isWatchlist
                  ? 'Tap the star on any asset to add it here.'
                  : 'Try a different search or filter.',
              textAlign: TextAlign.center,
              style: LuxuryTheme.labelStyle(size: 13.0),
            ),
          ),
        ],
      ),
    );
  }
}
