import 'package:flutter/material.dart';
import '../theme/luxury_theme.dart';
import '../state/portfolio_state.dart';
import 'main_navigation_holder.dart';
import '../widgets/matrix_grid_background.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Step 2 Quiz selections
  final List<String> _quizAssets = ['🪙 Crypto', '📈 Stocks', '🏠 Real Estate', '💵 Cash'];
  final Set<String> _selectedQuiz = {'🪙 Crypto', '📈 Stocks', '💵 Cash'};

  // Step 3 Currency selections
  final List<String> _currencies = ['USD', 'EUR', 'GBP', 'PKR'];
  String _selectedCurrency = 'USD';

  // Step 4 Wealth goal selections
  final List<double> _goals = [
    10000, 25000, 50000, 100000, 250000, 500000, 1000000, 2500000, 5000000
  ];
  int _selectedGoalIndex = 4; // Default $250,000

  void _nextPage() {
    if (_currentPage < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      // Save state and navigate to Dashboard
      final state = PortfolioProvider.of(context);
      
      // Update selected categories (strip icons)
      final cleanQuiz = _selectedQuiz.map((e) => e.substring(2)).toList();
      state.updateQuizAssets(cleanQuiz);
      
      // Update currency
      state.updateBaseCurrency(_selectedCurrency);
      
      // Update wealth goal
      state.updateWealthGoal(_goals[_selectedGoalIndex]);
      
      // Set onboarding as complete
      state.completeOnboarding();

      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const MainNavigationHolder(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MatrixGridBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Top progress indicator
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'FinGlow',
                      style: LuxuryTheme.headlineStyle(size: 20.0, color: LuxuryColors.accentGold),
                    ),
                    Row(
                      children: List.generate(5, (index) {
                        final isActive = index == _currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(left: 6.0),
                          width: isActive ? 24.0 : 6.0,
                          height: 6.0,
                          decoration: BoxDecoration(
                            color: isActive ? LuxuryColors.accentGold : LuxuryColors.borderGray,
                            borderRadius: BorderRadius.circular(3.0),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),

              // Page Content
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(), // Force using the next buttons
                  onPageChanged: (page) {
                    setState(() {
                      _currentPage = page;
                    });
                  },
                  children: [
                    _buildWelcomeStep(),
                    _buildQuizStep(),
                    _buildCurrencyStep(),
                    _buildGoalStep(),
                    _buildCompleteStep(),
                  ],
                ),
              ),

              // Bottom Capsule Action Button (56px, rounded 28, Gold, dark text)
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Container(
                  width: double.infinity,
                  height: 56.0,
                  decoration: BoxDecoration(
                    gradient: LuxuryGradients.goldButton,
                    borderRadius: BorderRadius.circular(28.0),
                    boxShadow: [
                      BoxShadow(
                        color: LuxuryColors.accentGold.withOpacity(0.3),
                        blurRadius: 16.0,
                        offset: const Offset(0, 6),
                      )
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _nextPage,
                      borderRadius: BorderRadius.circular(28.0),
                      child: Center(
                        child: Text(
                          _currentPage == 0
                              ? 'Get Started'
                              : _currentPage == 4
                                  ? 'Setup Portfolio'
                                  : 'Continue',
                          style: LuxuryTheme.headlineStyle(size: 16.0, color: LuxuryColors.onAccent),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // STEP 1 - Welcome Page
  Widget _buildWelcomeStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Elegant floating dashboard cards preview
          Stack(
            alignment: Alignment.center,
            children: [
              // Outer glow circle
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.transparent,
                  boxShadow: [
                    BoxShadow(
                      color: LuxuryColors.accentGold.withOpacity(0.08),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
              ),
              // Floating stock tickers card (BTC)
              Transform.translate(
                offset: const Offset(-18, -42),
                child: Transform.rotate(
                  angle: -0.08,
                  child: Container(
                    width: 240,
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      gradient: LuxuryGradients.goldMesh,
                      border: Border.all(color: LuxuryColors.borderGray, width: 1.0),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: LuxuryColors.accentGold.withOpacity(0.06),
                          blurRadius: 16,
                          spreadRadius: 1,
                        ),
                        BoxShadow(
                          color: const Color(0xFF1B2A4A).withOpacity(0.12),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 24.0,
                          height: 3.0,
                          decoration: BoxDecoration(
                            color: LuxuryColors.accentGold,
                            borderRadius: BorderRadius.circular(1.5),
                          ),
                        ),
                        const SizedBox(height: 12.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('BTC', style: LuxuryTheme.tickerStyle()),
                            Text('+4.82%', style: LuxuryTheme.dataStyle(size: 13.0, color: LuxuryColors.trendUp)),
                          ],
                        ),
                        const SizedBox(height: 6.0),
                        Text(r'$64,250.00', style: LuxuryTheme.dataStyle(size: 20.0)),
                      ],
                    ),
                  ),
                ),
              ),
              // Floating stock ticker card 2 (AAPL)
              Transform.translate(
                offset: const Offset(22, 48),
                child: Transform.rotate(
                  angle: 0.05,
                  child: Container(
                    width: 210,
                    padding: const EdgeInsets.all(14.0),
                    decoration: BoxDecoration(
                      gradient: LuxuryGradients.cardMesh,
                      border: Border.all(color: LuxuryColors.borderGray, width: 1.0),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: LuxuryColors.trendUp.withOpacity(0.04),
                          blurRadius: 14,
                          spreadRadius: 1,
                        ),
                        BoxShadow(
                          color: const Color(0xFF1B2A4A).withOpacity(0.12),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 24.0,
                          height: 3.0,
                          decoration: BoxDecoration(
                            color: LuxuryColors.trendUp,
                            borderRadius: BorderRadius.circular(1.5),
                          ),
                        ),
                        const SizedBox(height: 12.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('AAPL', style: LuxuryTheme.tickerStyle(size: 13.0)),
                                Text(r'$182.40', style: LuxuryTheme.dataStyle(size: 16.0)),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                              decoration: BoxDecoration(
                                color: LuxuryColors.trendUp.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: Text('+0.85%', style: LuxuryTheme.dataStyle(size: 11.0, color: LuxuryColors.trendUp)),
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              )
            ],
          ),
          const SizedBox(height: 64.0),
          Text(
            'Track Your Net Worth',
            textAlign: TextAlign.center,
            style: LuxuryTheme.headlineStyle(size: 32.0),
          ),
          const SizedBox(height: 16.0),
          Text(
            'Monitor stocks, crypto, and local assets in one clean workspace.',
            textAlign: TextAlign.center,
            style: LuxuryTheme.bodyStyle(size: 16.0, color: LuxuryColors.textSecondary),
          ),
        ],
      ),
    );
  }

  // STEP 2 - Quiz Page
  Widget _buildQuizStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Assets to Track',
            style: LuxuryTheme.headlineStyle(size: 28.0),
          ),
          const SizedBox(height: 12.0),
          Text(
            'Select which financial classes are currently in your portfolio.',
            style: LuxuryTheme.bodyStyle(size: 15.0, color: LuxuryColors.textSecondary),
          ),
          const SizedBox(height: 36.0),
          // Vertical selector chips
          ..._quizAssets.map((asset) {
            final isSelected = _selectedQuiz.contains(asset);
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    if (_selectedQuiz.length > 1) {
                      _selectedQuiz.remove(asset);
                    }
                  } else {
                    _selectedQuiz.add(asset);
                  }
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 16.0),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 18.0),
                decoration: BoxDecoration(
                  color: isSelected ? LuxuryColors.accentGold.withOpacity(0.06) : LuxuryColors.cardBg,
                  borderRadius: BorderRadius.circular(20.0),
                  border: Border.all(
                    color: isSelected ? LuxuryColors.accentGold : LuxuryColors.borderGray,
                    width: isSelected ? 1.5 : 1.0,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: LuxuryColors.accentGold.withOpacity(0.1),
                            blurRadius: 10,
                          )
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      asset,
                      style: LuxuryTheme.headlineStyle(
                        size: 18.0,
                        color: isSelected ? LuxuryColors.accentGold : LuxuryColors.textPrimary,
                      ),
                    ),
                    if (isSelected)
                      const Icon(Icons.check_circle_rounded, color: LuxuryColors.accentGold)
                    else
                      const Icon(Icons.circle_outlined, color: LuxuryColors.textSecondary),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // STEP 3 - Currency Selection Page
  Widget _buildCurrencyStep() {
    final currencyLabels = {
      'USD': (r'$', 'United States Dollar'),
      'EUR': ('€', 'Eurozone Currency'),
      'GBP': ('£', 'Great British Pound'),
      'PKR': ('Rs', 'Pakistani Rupee')
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose Base Currency',
            style: LuxuryTheme.headlineStyle(size: 28.0),
          ),
          const SizedBox(height: 12.0),
          Text(
            'All your assets will be automatically converted and summed in this base unit.',
            style: LuxuryTheme.bodyStyle(size: 15.0, color: LuxuryColors.textSecondary),
          ),
          const SizedBox(height: 48.0),
          // Vertical Layout for currencies to look extremely premium
          Column(
            children: _currencies.map((currency) {
              final isSelected = _selectedCurrency == currency;
              final info = currencyLabels[currency]!;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCurrency = currency;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 16.0),
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: isSelected ? LuxuryColors.accentGold : LuxuryColors.cardBg,
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(
                      color: isSelected ? LuxuryColors.accentGold : LuxuryColors.borderGray,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: isSelected ? LuxuryColors.onAccent : LuxuryColors.surfaceAlt,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          info.$1,
                          style: LuxuryTheme.headlineStyle(
                            size: 18.0,
                            color: isSelected ? LuxuryColors.accentGoldBright : LuxuryColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16.0),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currency,
                            style: LuxuryTheme.tickerStyle(
                              size: 16.0,
                              color: isSelected ? LuxuryColors.onAccent : LuxuryColors.textPrimary,
                            ),
                          ),
                          Text(
                            info.$2,
                            style: LuxuryTheme.labelStyle(
                              size: 12.0,
                              color: isSelected ? LuxuryColors.onAccent.withOpacity(0.75) : LuxuryColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      if (isSelected)
                        const Icon(Icons.radio_button_checked_rounded, color: LuxuryColors.onAccent)
                      else
                        const Icon(Icons.radio_button_off_rounded, color: LuxuryColors.textSecondary),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // STEP 4 - Wealth Goal ListWheelScrollView
  Widget _buildGoalStep() {
    final currencySymbol = _selectedCurrency == 'USD'
        ? r'$'
        : _selectedCurrency == 'EUR'
            ? '€'
            : _selectedCurrency == 'GBP'
                ? '£'
                : 'Rs ';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Target Net Worth',
            style: LuxuryTheme.headlineStyle(size: 28.0),
          ),
          const SizedBox(height: 12.0),
          Text(
            'Select your target wealth goal to track progress and gauge milestones.',
            style: LuxuryTheme.bodyStyle(size: 15.0, color: LuxuryColors.textSecondary),
          ),
          const SizedBox(height: 48.0),
          // 3D Picker
          SizedBox(
            height: 220,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Highlight box in middle
                Container(
                  height: 54,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: LuxuryColors.cardBg,
                    border: Border.symmetric(
                      horizontal: BorderSide(color: LuxuryColors.accentGold.withOpacity(0.4), width: 1.0),
                    ),
                  ),
                ),
                ListWheelScrollView.useDelegate(
                  itemExtent: 50.0,
                  perspective: 0.003,
                  diameterRatio: 1.2,
                  physics: const FixedExtentScrollPhysics(),
                  onSelectedItemChanged: (index) {
                    setState(() {
                      _selectedGoalIndex = index;
                    });
                  },
                  childDelegate: ListWheelChildBuilderDelegate(
                    childCount: _goals.length,
                    builder: (context, index) {
                      final goalVal = _goals[index];
                      final isSelected = index == _selectedGoalIndex;
                      
                      // Format goal value with commas
                      String formattedGoal = goalVal >= 1000000 
                          ? '${(goalVal / 1000000).toStringAsFixed(1)}M'
                          : '${(goalVal / 1000).toStringAsFixed(0)}K';

                      return Center(
                        child: Text(
                          '$currencySymbol$formattedGoal',
                          style: LuxuryTheme.dataStyle(
                            size: isSelected ? 26.0 : 18.0,
                            color: isSelected ? LuxuryColors.accentGold : LuxuryColors.textSecondary,
                            weight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // STEP 5 - Complete Setup Summary
  Widget _buildCompleteStep() {
    final currencySymbol = _selectedCurrency == 'USD'
        ? r'$'
        : _selectedCurrency == 'EUR'
            ? '€'
            : _selectedCurrency == 'GBP'
                ? '£'
                : 'Rs ';
    final double goal = _goals[_selectedGoalIndex];
    String formattedGoal = goal >= 1000000 
        ? '${(goal / 1000000).toStringAsFixed(1)}M'
        : '${(goal / 1000).toStringAsFixed(0)}K';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Glowing gold key/checkmark
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: LuxuryColors.cardBg,
              border: Border.all(color: LuxuryColors.accentGold, width: 2.0),
              boxShadow: [
                BoxShadow(
                  color: LuxuryColors.accentGold.withOpacity(0.18),
                  blurRadius: 20,
                  spreadRadius: 2,
                )
              ]
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              color: LuxuryColors.accentGold,
              size: 40.0,
            ),
          ),
          const SizedBox(height: 36.0),
          Text(
            'Workspace Primed',
            style: LuxuryTheme.headlineStyle(size: 30.0),
          ),
          const SizedBox(height: 12.0),
          Text(
            'FinGlow is configured to track your luxury financial assets.',
            textAlign: TextAlign.center,
            style: LuxuryTheme.bodyStyle(size: 15.0, color: LuxuryColors.textSecondary),
          ),
          const SizedBox(height: 40.0),
          // Configuration summary box
          Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: LuxuryColors.cardBg,
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(color: LuxuryColors.borderGray),
            ),
            child: Column(
              children: [
                _buildSummaryRow('Base Currency', '$_selectedCurrency ($currencySymbol)'),
                const Divider(color: LuxuryColors.borderGray, height: 24.0),
                _buildSummaryRow('Wealth Target', '$currencySymbol$formattedGoal'),
                const Divider(color: LuxuryColors.borderGray, height: 24.0),
                _buildSummaryRow(
                  'Tracking Assets',
                  _selectedQuiz.map((e) => e.substring(2)).join(', '),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: LuxuryTheme.bodyStyle(size: 14.0, color: LuxuryColors.textSecondary)),
        Text(value, style: LuxuryTheme.headlineStyle(size: 14.0, color: LuxuryColors.textPrimary)),
      ],
    );
  }
}
