import 'dart:math';

enum AssetCategory { crypto, stock, realEstate, cash }

class ChartPoint {
  final DateTime time;
  final double value;

  ChartPoint(this.time, this.value);
}

class Asset {
  final String symbol;
  final String name;
  final AssetCategory category;
  double price;
  double change24h; // in percentage, e.g., +2.82 or -1.45
  final List<double> sparkline;
  final List<ChartPoint> history;

  Asset({
    required this.symbol,
    required this.name,
    required this.category,
    required this.price,
    required this.change24h,
    required this.sparkline,
    required this.history,
  });

  bool get isUp => change24h >= 0;

  // Static helper to generate realistic historical data points
  static List<ChartPoint> generateMockHistory(double basePrice, int pointsCount, {bool isPositive = true}) {
    final List<ChartPoint> points = [];
    final random = Random();
    DateTime time = DateTime.now().subtract(Duration(days: pointsCount));
    double currentPrice = basePrice * (isPositive ? 0.90 : 1.10);

    for (int i = 0; i < pointsCount; i++) {
      time = time.add(const Duration(days: 1));
      // Random walk with a drift
      final drift = isPositive ? 0.25 : -0.15;
      final volatility = basePrice * 0.02;
      final change = (random.nextDouble() - 0.45 + (drift / 10)) * volatility;
      currentPrice += change;
      if (currentPrice < 0) currentPrice = 0.1;
      points.add(ChartPoint(time, currentPrice));
    }
    return points;
  }

  static List<double> extractSparkline(List<ChartPoint> points) {
    return points.map((p) => p.value).toList();
  }

  // Preset Mock Assets
  static List<Asset> getMockAssets() {
    // Bitcoin
    final btcHistory = generateMockHistory(64250.00, 30, isPositive: true);
    final btc = Asset(
      symbol: 'BTC',
      name: 'Bitcoin',
      category: AssetCategory.crypto,
      price: 64250.00,
      change24h: 1.45,
      sparkline: extractSparkline(btcHistory),
      history: btcHistory,
    );

    // Ethereum
    final ethHistory = generateMockHistory(3480.00, 30, isPositive: false);
    final eth = Asset(
      symbol: 'ETH',
      name: 'Ethereum',
      category: AssetCategory.crypto,
      price: 3480.00,
      change24h: -2.30,
      sparkline: extractSparkline(ethHistory),
      history: ethHistory,
    );

    // Solana
    final solHistory = generateMockHistory(145.20, 30, isPositive: true);
    final sol = Asset(
      symbol: 'SOL',
      name: 'Solana',
      category: AssetCategory.crypto,
      price: 145.20,
      change24h: 4.82,
      sparkline: extractSparkline(solHistory),
      history: solHistory,
    );

    // Apple
    final aaplHistory = generateMockHistory(182.40, 30, isPositive: true);
    final aapl = Asset(
      symbol: 'AAPL',
      name: 'Apple Inc.',
      category: AssetCategory.stock,
      price: 182.40,
      change24h: 0.85,
      sparkline: extractSparkline(aaplHistory),
      history: aaplHistory,
    );

    // Tesla
    final tslaHistory = generateMockHistory(178.60, 30, isPositive: false);
    final tsla = Asset(
      symbol: 'TSLA',
      name: 'Tesla Motors',
      category: AssetCategory.stock,
      price: 178.60,
      change24h: -1.95,
      sparkline: extractSparkline(tslaHistory),
      history: tslaHistory,
    );

    // NVIDIA
    final nvdaHistory = generateMockHistory(875.12, 30, isPositive: true);
    final nvda = Asset(
      symbol: 'NVDA',
      name: 'NVIDIA Corp.',
      category: AssetCategory.stock,
      price: 875.12,
      change24h: 6.24,
      sparkline: extractSparkline(nvdaHistory),
      history: nvdaHistory,
    );

    // London Real Estate
    final reHistory = generateMockHistory(450000.00, 30, isPositive: true);
    final realEstate = Asset(
      symbol: 'LNDN',
      name: 'London Real Estate',
      category: AssetCategory.realEstate,
      price: 450000.00,
      change24h: 0.12,
      sparkline: extractSparkline(reHistory),
      history: reHistory,
    );

    // US Dollars (Cash)
    final cashHistory = List.generate(30, (index) => ChartPoint(DateTime.now().subtract(Duration(days: 30 - index)), 10000.0));
    final cash = Asset(
      symbol: 'USD_CASH',
      name: 'Cash Reserves',
      category: AssetCategory.cash,
      price: 10000.00,
      change24h: 0.00,
      sparkline: cashHistory.map((p) => p.value).toList(),
      history: cashHistory,
    );

    return [btc, eth, sol, aapl, tsla, nvda, realEstate, cash];
  }
}
