import 'package:flutter/material.dart';
import '../theme/luxury_theme.dart';
import '../state/portfolio_state.dart';
import '../models/asset.dart';
import '../widgets/custom_numeric_keypad.dart';

class AddTransactionSheet extends StatefulWidget {
  final String? preselectedSymbol;
  final bool? preselectedIsBuy;

  const AddTransactionSheet({
    super.key,
    this.preselectedSymbol,
    this.preselectedIsBuy,
  });

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  late String _selectedSymbol;
  late bool _isBuy;
  String _amountStr = '';

  @override
  void initState() {
    super.initState();
    _selectedSymbol = widget.preselectedSymbol ?? 'BTC';
    _isBuy = widget.preselectedIsBuy ?? true;
  }

  void _handleKeyPress(String key) {
    setState(() {
      if (key == 'backspace') {
        if (_amountStr.isNotEmpty) {
          _amountStr = _amountStr.substring(0, _amountStr.length - 1);
        }
      } else if (key == '.') {
        if (!_amountStr.contains('.')) {
          if (_amountStr.isEmpty) {
            _amountStr = '0.';
          } else {
            _amountStr += '.';
          }
        }
      } else {
        // Limit to 9 digits to avoid layout overflow
        if (_amountStr.length < 9) {
          _amountStr += key;
        }
      }
    });
  }

  void _submitTransaction(PortfolioState state) {
    final double? quantity = double.tryParse(_amountStr);
    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: LuxuryColors.trendDown,
          content: Text(
            'Please enter a valid amount.',
            style: LuxuryTheme.bodyStyle(color: LuxuryColors.textPrimary, weight: FontWeight.bold),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final assetIndex = state.assets.indexWhere((a) => a.symbol == _selectedSymbol);
    if (assetIndex == -1) return;
    final asset = state.assets[assetIndex];

    // Calculate total cost
    final totalCost = quantity * asset.price;
    final cashAvailable = state.holdings['USD_CASH'] ?? 0.0;

    // Check cash balance on Buy
    if (_isBuy && totalCost > cashAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: LuxuryColors.trendDown,
          content: Text(
            'Insufficient cash balance (Need ${state.formatValue(totalCost)}).',
            style: LuxuryTheme.bodyStyle(color: LuxuryColors.textPrimary, weight: FontWeight.bold),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Check holdings on Sell
    if (!_isBuy) {
      final currentHolding = state.holdings[_selectedSymbol] ?? 0.0;
      if (quantity > currentHolding) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: LuxuryColors.trendDown,
            content: Text(
              'Insufficient holdings (You own $currentHolding $_selectedSymbol).',
              style: LuxuryTheme.bodyStyle(color: LuxuryColors.textPrimary, weight: FontWeight.bold),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
    }

    // Save transaction
    state.addTransaction(_selectedSymbol, quantity, asset.price, _isBuy);

    Navigator.pop(context);

    // Show beautiful success banner
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: LuxuryColors.cardBg,
        duration: const Duration(seconds: 3),
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: LuxuryColors.trendUp),
            const SizedBox(width: 12.0),
            Expanded(
              child: Text(
                'Successfully ${_isBuy ? 'bought' : 'sold'} $quantity $_selectedSymbol.',
                style: LuxuryTheme.bodyStyle(color: LuxuryColors.textPrimary),
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
          side: const BorderSide(color: LuxuryColors.borderGray, width: 1.0),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = PortfolioProvider.of(context);
    
    // Get currently selected asset details
    final assetIndex = state.assets.indexWhere((a) => a.symbol == _selectedSymbol);
    final asset = assetIndex != -1 ? state.assets[assetIndex] : state.assets.first;
    
    final double price = asset.price;
    final double quantity = double.tryParse(_amountStr) ?? 0.0;
    final double estimatedTotal = quantity * price;

    // Filter out cash from trade options
    final tradeableAssets = state.assets.where((a) => a.symbol != 'USD_CASH').toList();

    return Container(
      decoration: const BoxDecoration(
        color: LuxuryColors.cardBg,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28.0),
          topRight: Radius.circular(28.0),
        ),
        border: Border(
          top: BorderSide(color: LuxuryColors.borderGray, width: 1.5),
        ),
      ),
      padding: EdgeInsets.only(
        top: 8.0,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16.0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag indicator handle
          Container(
            width: 40.0,
            height: 4.0,
            decoration: BoxDecoration(
              color: LuxuryColors.borderGray,
              borderRadius: BorderRadius.circular(2.0),
            ),
          ),
          const SizedBox(height: 16.0),

          // Title & Buy/Sell Toggle
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'New Transaction',
                  style: LuxuryTheme.headlineStyle(size: 18.0),
                ),
                // Toggle Button Buy / Sell
                Container(
                  padding: const EdgeInsets.all(3.0),
                  decoration: BoxDecoration(
                    color: LuxuryColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => setState(() => _isBuy = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                          decoration: BoxDecoration(
                            color: _isBuy ? LuxuryColors.trendUp : Colors.transparent,
                            borderRadius: BorderRadius.circular(16.0),
                          ),
                          child: Text(
                            'Buy',
                            style: LuxuryTheme.headlineStyle(
                              size: 12.0,
                              color: _isBuy ? Colors.white : LuxuryColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _isBuy = false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                          decoration: BoxDecoration(
                            color: !_isBuy ? LuxuryColors.trendDown : Colors.transparent,
                            borderRadius: BorderRadius.circular(16.0),
                          ),
                          child: Text(
                            'Sell',
                            style: LuxuryTheme.headlineStyle(
                              size: 12.0,
                              color: !_isBuy ? Colors.white : LuxuryColors.textSecondary,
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
          const SizedBox(height: 16.0),

          // Ticker selection dropdown & Live price info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              decoration: BoxDecoration(
                color: LuxuryColors.surfaceAlt,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: LuxuryColors.borderGray, width: 1.0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Asset Ticker:',
                    style: LuxuryTheme.labelStyle(size: 13.0),
                  ),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedSymbol,
                      dropdownColor: LuxuryColors.cardBg,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: LuxuryColors.accentGold),
                      style: LuxuryTheme.headlineStyle(size: 15.0, color: LuxuryColors.accentGold),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedSymbol = newValue;
                          });
                        }
                      },
                      items: tradeableAssets.map<DropdownMenuItem<String>>((Asset tradeAsset) {
                        return DropdownMenuItem<String>(
                          value: tradeAsset.symbol,
                          child: Text('${tradeAsset.symbol} - ${tradeAsset.name}'),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20.0),

          // Large Entry Display
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      _amountStr.isEmpty ? '0.00' : _amountStr,
                      style: LuxuryTheme.dataStyle(
                        size: 40.0,
                        color: _amountStr.isEmpty ? LuxuryColors.textSecondary.withOpacity(0.4) : LuxuryColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    Text(
                      _selectedSymbol,
                      style: LuxuryTheme.tickerStyle(size: 18.0, color: LuxuryColors.accentGold),
                    ),
                  ],
                ),
                const SizedBox(height: 6.0),
                Text(
                  '≈ ${state.formatValue(estimatedTotal)}',
                  style: LuxuryTheme.dataStyle(size: 15.0, color: LuxuryColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16.0),

          // Flat numeric keyboard grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: CustomNumericKeypad(
              onKeyPress: _handleKeyPress,
            ),
          ),
          const SizedBox(height: 16.0),

          // Action Capsule Button (56px, rounded 28)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: SizedBox(
              width: double.infinity,
              height: 56.0,
              child: ElevatedButton(
                onPressed: () => _submitTransaction(state),
                style: ElevatedButton.styleFrom(
                  backgroundColor: LuxuryColors.accentGold,
                  foregroundColor: LuxuryColors.onAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28.0),
                  ),
                  elevation: 4.0,
                  shadowColor: LuxuryColors.accentGold.withOpacity(0.3),
                ),
                child: Text(
                  'Add to Portfolio',
                  style: LuxuryTheme.headlineStyle(size: 16.0, color: LuxuryColors.onAccent),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
