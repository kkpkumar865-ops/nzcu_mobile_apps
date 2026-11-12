import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_nav_bar/google_nav_bar.dart';

import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/views/Homeviewscreens/earnings.dart';
import 'package:nzcu_driver/views/Homeviewscreens/home_screen.dart';
import 'package:nzcu_driver/views/Homeviewscreens/home_maps_screen.dart';
import 'package:nzcu_driver/views/Homeviewscreens/profile_screen.dart';
import 'package:nzcu_driver/views/Homeviewscreens/rideHistory_screen.dart';

class BottomnavmainScreen extends StatefulWidget {
  final bool? isOnDuty;
  final dynamic rideData;
  final bool isFirstLaunch;
  final bool startWithMaps;
  final int initialIndex;

  const BottomnavmainScreen({
    super.key,
    this.startWithMaps = false,
    this.rideData,
    this.isOnDuty,
    this.isFirstLaunch = false,
    this.initialIndex = 0,
  });

  @override
  State<BottomnavmainScreen> createState() => _BottomnavmainScreenState();
}

class _BottomnavmainScreenState extends State<BottomnavmainScreen> {
  static const int _tabCount = 4;

  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = _validatedIndex(widget.initialIndex);
  }

  @override
  void didUpdateWidget(covariant BottomnavmainScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialIndex != widget.initialIndex) {
      _selectedIndex = _validatedIndex(widget.initialIndex);
    }
  }

  int _validatedIndex(int index) {
    return index.clamp(0, _tabCount - 1);
  }

  void _onTabChanged(int index) {
    if (index == _selectedIndex || index < 0 || index >= _tabCount) {
      return;
    }

    setState(() {
      _selectedIndex = index;
    });
  }

  List<Widget> _buildPages() {
    return [
      widget.startWithMaps
          ? HomeMapsScreen()
          : HomeScreen(
              isOnDuty: widget.isOnDuty,
              isFirstLaunch: widget.isFirstLaunch,
            ),
      const RidehistoryScreen(),
      const Earnings(),
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final width = size.width;
    final height = size.height;

    final iconSize = (width * 0.06).clamp(20.0, 28.0);
    final navIconSize = (width * 0.068).clamp(22.0, 30.0);

    final inactiveColor = Colors.grey;
    final activeColor = AppColors.primaryRed;
    final activeBackgroundColor = activeColor.withValues(alpha: 0.1);

    final pages = _buildPages();

    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(width: 1, color: Colors.grey.shade300),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: width * 0.04,
              vertical: height * 0.01,
            ),
            child:
                GNav(
                      rippleColor: activeBackgroundColor,
                      hoverColor: activeBackgroundColor,
                      gap: width * 0.016,
                      activeColor: activeColor,
                      iconSize: navIconSize,
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.05,
                        vertical: height * 0.015,
                      ),
                      duration: const Duration(milliseconds: 400),
                      tabBackgroundColor: activeBackgroundColor,
                      color: inactiveColor,
                      selectedIndex: _selectedIndex,
                      onTabChange: _onTabChanged,
                      tabs: [
                        GButton(
                          icon: Icons.home,
                          text: 'Home',
                          iconSize: iconSize,
                          leading: Image.asset(
                            'assets/icons/home.png',
                            width: iconSize,
                            height: iconSize,
                            color: _selectedIndex == 0
                                ? activeColor
                                : inactiveColor,
                          ),
                        ),
                        GButton(
                          icon: Icons.directions_car,
                          text: 'Rides',
                          iconSize: iconSize,
                          leading: Image.asset(
                            'assets/icons/rides.png',
                            width: iconSize,
                            height: iconSize,
                            color: _selectedIndex == 1
                                ? activeColor
                                : inactiveColor,
                          ),
                        ),
                        GButton(
                          icon: Icons.account_balance_wallet,
                          text: 'Wallet',
                          iconSize: iconSize,
                          leading: Image.asset(
                            'assets/icons/wallet.png',
                            width: iconSize,
                            height: iconSize,
                            color: _selectedIndex == 2
                                ? activeColor
                                : inactiveColor,
                          ),
                        ),
                        GButton(
                          icon: Icons.person,
                          text: 'Profile',
                          iconSize: iconSize,
                          leading: Image.asset(
                            'assets/icons/profile.png',
                            width: iconSize,
                            height: iconSize,
                            color: _selectedIndex == 3
                                ? activeColor
                                : inactiveColor,
                          ),
                        ),
                      ],
                    )
                    .animate()
                    .fade(duration: 900.ms, curve: Curves.easeInOut)
                    .scale(
                      begin: const Offset(0.95, 0.95),
                      end: const Offset(1, 1),
                    )
                    .slide(
                      begin: const Offset(1, 0),
                      end: const Offset(0, 0),
                      curve: Curves.easeInOut,
                    ),
          ),
        ),
      ),
    );
  }
}
