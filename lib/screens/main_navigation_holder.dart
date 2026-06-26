import 'package:flutter/material.dart';
import '../theme/luxury_theme.dart';
import '../widgets/matrix_grid_background.dart';
import 'dashboard_tab.dart';
import 'market_tab.dart';
import 'activity_tab.dart';
import 'profile_tab.dart';

class MainNavigationHolder extends StatefulWidget {
  const MainNavigationHolder({super.key});

  @override
  State<MainNavigationHolder> createState() => _MainNavigationHolderState();
}

class _MainNavigationHolderState extends State<MainNavigationHolder> {
  int _currentIndex = 0;

  final List<Widget> _tabs = [
    const DashboardTab(),
    const MarketTab(),
    const ActivityTab(),
    const ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MatrixGridBackground(
        child: IndexedStack(
          index: _currentIndex,
          children: _tabs,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: LuxuryColors.primaryBg,
          border: Border(
            top: BorderSide(
              color: LuxuryColors.borderGray,
              width: 1.0,
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.dashboard_customize_outlined, Icons.dashboard_customize, 'Dashboard'),
                _buildNavItem(1, Icons.analytics_outlined, Icons.analytics, 'Markets'),
                _buildNavItem(2, Icons.receipt_long_outlined, Icons.receipt_long, 'Activity'),
                _buildNavItem(3, Icons.account_circle_outlined, Icons.account_circle, 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData inactiveIcon, IconData activeIcon, String label) {
    final bool isSelected = _currentIndex == index;
    final color = isSelected ? LuxuryColors.accentGold : LuxuryColors.textSecondary;

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 6.0),
            decoration: BoxDecoration(
              color: isSelected ? LuxuryColors.accentGold.withOpacity(0.12) : Colors.transparent,
              borderRadius: BorderRadius.circular(20.0),
            ),
            child: Icon(
              isSelected ? activeIcon : inactiveIcon,
              color: color,
              size: 24.0,
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            label,
            style: LuxuryTheme.labelStyle(
              size: 11.0,
              color: color,
              weight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
