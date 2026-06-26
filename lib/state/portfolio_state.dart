import 'package:flutter/material.dart';
import '../models/asset.dart';

class TransactionItem {
  final String symbol;
  final double amount;
  final double price;
  final bool isBuy;
  final DateTime date;

  TransactionItem({
    required this.symbol,
    required this.amount,
    required this.price,
    required this.isBuy,
    required this.date,
  });
}

class PortfolioState extends ChangeNotifier {
  // Available assets
  final List<Asset> _assets = Asset.getMockAssets();

  // Holdings quantities (initialized to match exactly $124,582.40)
  // 60% Crypto, 30% Stocks, 10% Cash
  final Map<String, double> _holdings = {
    'BTC': 0.95,        // $61,037.50
    'ETH': 3.5,         // $12,180.00
    'SOL': 10.5,        // $1,524.60
    'AAPL': 80.0,       // $14,592.00
    'TSLA': 50.0,       // $8,930.00
    'NVDA': 16.0,       // $14,001.92
    'USD_CASH': 12316.38 // $12,316.38
  };

  // Transaction history
  final List<TransactionItem> _transactions = [
    TransactionItem(symbol: 'BTC', amount: 0.1, price: 62500.0, isBuy: true, date: DateTime.now().subtract(const Duration(days: 2))),
    TransactionItem(symbol: 'AAPL', amount: 10, price: 178.5, isBuy: true, date: DateTime.now().subtract(const Duration(days: 4))),
    TransactionItem(symbol: 'ETH', amount: 1.5, price: 3600.0, isBuy: false, date: DateTime.now().subtract(const Duration(days: 5))),
  ];

  // User Settings
  String _currencyCode = 'USD';
  String _currencySymbol = r'$';
  double _currencyRate = 1.0; // Conversion rate relative to USD
  double _wealthGoal = 250000.0;
  bool _biometricEnabled = true;
  bool _hasCompletedOnboarding = false;

  // Selected Quiz items from Onboarding
  List<String> _selectedQuizAssets = ['Crypto', 'Stocks', 'Cash'];

  // Watchlist (favorited asset symbols)
  final Set<String> _watchlist = {'BTC', 'ETH', 'AAPL'};

  // Getters
  List<Asset> get assets => _assets;
  Map<String, double> get holdings => _holdings;
  List<TransactionItem> get transactions => _transactions;
  String get currencyCode => _currencyCode;
  String get currencySymbol => _currencySymbol;
  double get currencyRate => _currencyRate;
  double get wealthGoal => _wealthGoal;
  bool get biometricEnabled => _biometricEnabled;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  List<String> get selectedQuizAssets => _selectedQuizAssets;
  Set<String> get watchlist => _watchlist;

  // Watchlist helpers
  bool isInWatchlist(String symbol) => _watchlist.contains(symbol);

  void toggleWatchlist(String symbol) {
    if (_watchlist.contains(symbol)) {
      _watchlist.remove(symbol);
    } else {
      _watchlist.add(symbol);
    }
    notifyListeners();
  }

  // Assets currently on the watchlist (in display order)
  List<Asset> get watchlistAssets =>
      _assets.where((a) => _watchlist.contains(a.symbol)).toList();

  // Currency mappings: code -> (symbol, rate_to_usd)
  final Map<String, (String, double)> _currencyMap = {
    'USD': (r'$', 1.0),
    'EUR': ('€', 0.92),
    'GBP': ('£', 0.79),
    'PKR': ('Rs', 278.0),
  };

  void completeOnboarding() {
    _hasCompletedOnboarding = true;
    notifyListeners();
  }

  void updateQuizAssets(List<String> categories) {
    _selectedQuizAssets = categories;
    notifyListeners();
  }

  void updateBaseCurrency(String code) {
    if (_currencyMap.containsKey(code)) {
      _currencyCode = code;
      _currencySymbol = _currencyMap[code]!.$1;
      _currencyRate = _currencyMap[code]!.$2;
      notifyListeners();
    }
  }

  void updateWealthGoal(double goal) {
    _wealthGoal = goal;
    notifyListeners();
  }

  void toggleBiometrics(bool enabled) {
    _biometricEnabled = enabled;
    notifyListeners();
  }

  // Get total balance in base currency
  double get totalBalanceUsd {
    double total = 0.0;
    _holdings.forEach((symbol, qty) {
      // Cash is held as a raw USD amount, not quantity × price.
      if (symbol == 'USD_CASH') {
        total += qty;
        return;
      }
      final assetIndex = _assets.indexWhere((a) => a.symbol == symbol);
      if (assetIndex != -1) {
        total += _assets[assetIndex].price * qty;
      }
    });
    return total;
  }

  double get totalBalanceBaseCurrency => totalBalanceUsd * _currencyRate;

  // Portfolio Split Percentages
  double get cryptoPercentage {
    double cryptoVal = 0.0;
    double total = totalBalanceUsd;
    if (total == 0) return 0.0;

    _holdings.forEach((symbol, qty) {
      final assetIndex = _assets.indexWhere((a) => a.symbol == symbol);
      if (assetIndex != -1 && _assets[assetIndex].category == AssetCategory.crypto) {
        cryptoVal += _assets[assetIndex].price * qty;
      }
    });
    return (cryptoVal / total) * 100;
  }

  double get stocksPercentage {
    double stocksVal = 0.0;
    double total = totalBalanceUsd;
    if (total == 0) return 0.0;

    _holdings.forEach((symbol, qty) {
      final assetIndex = _assets.indexWhere((a) => a.symbol == symbol);
      if (assetIndex != -1 && _assets[assetIndex].category == AssetCategory.stock) {
        stocksVal += _assets[assetIndex].price * qty;
      }
    });
    return (stocksVal / total) * 100;
  }

  double get cashPercentage {
    double cashVal = 0.0;
    double total = totalBalanceUsd;
    if (total == 0) return 0.0;

    _holdings.forEach((symbol, qty) {
      if (symbol == 'USD_CASH') {
        cashVal += qty;
      }
    });
    return (cashVal / total) * 100;
  }

  double get realEstatePercentage {
    double reVal = 0.0;
    double total = totalBalanceUsd;
    if (total == 0) return 0.0;

    _holdings.forEach((symbol, qty) {
      final assetIndex = _assets.indexWhere((a) => a.symbol == symbol);
      if (assetIndex != -1 && _assets[assetIndex].category == AssetCategory.realEstate) {
        reVal += _assets[assetIndex].price * qty;
      }
    });
    return (reVal / total) * 100;
  }

  // Formatting helper
  String formatValue(double usdValue) {
    final converted = usdValue * _currencyRate;
    if (_currencyCode == 'PKR') {
      return '$_currencySymbol ${converted.toStringAsFixed(2)}';
    } else {
      // standard $124,582.40 style
      return '$_currencySymbol${_formatWithCommas(converted)}';
    }
  }

  String _formatWithCommas(double val) {
    final parts = val.toStringAsFixed(2).split('.');
    final RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    parts[0] = parts[0].replaceAllMapped(reg, (Match match) => '${match[1]},');
    return parts.join('.');
  }

  // Add a transaction
  void addTransaction(String symbol, double amount, double price, bool isBuy) {
    // Add transaction to list
    _transactions.insert(
      0,
      TransactionItem(
        symbol: symbol,
        amount: amount,
        price: price,
        isBuy: isBuy,
        date: DateTime.now(),
      ),
    );

    // Update holdings
    final currentQty = _holdings[symbol] ?? 0.0;
    if (isBuy) {
      _holdings[symbol] = currentQty + amount;
      // Deduct from cash
      final cost = amount * price;
      _holdings['USD_CASH'] = (_holdings['USD_CASH'] ?? 0.0) - cost;
    } else {
      _holdings[symbol] = currentQty - amount;
      if ((_holdings[symbol] ?? 0.0) < 0) _holdings[symbol] = 0.0;
      // Add to cash
      final proceeds = amount * price;
      _holdings['USD_CASH'] = (_holdings['USD_CASH'] ?? 0.0) + proceeds;
    }

    notifyListeners();
  }
}

class PortfolioProvider extends InheritedNotifier<PortfolioState> {
  const PortfolioProvider({
    super.key,
    required super.notifier,
    required super.child,
  });

  static PortfolioState of(BuildContext context) {
    final state = context.dependOnInheritedWidgetOfExactType<PortfolioProvider>()?.notifier;
    if (state == null) {
      throw Exception('PortfolioProvider not found in context');
    }
    return state;
  }
}
