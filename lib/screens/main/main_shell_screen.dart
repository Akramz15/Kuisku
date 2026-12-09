import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../decks/deck_list_screen.dart';
import '../history/history_screen.dart';
import '../home/home_screen.dart';
import '../trivia/trivia_explore_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key, this.initialTabIndex = 0});

  final int initialTabIndex;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTabIndex.clamp(0, 3);
  }

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final primary = AppColors.primary(brightness);

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(onSwitchTab: _selectTab),
          const DeckListScreen(),
          const TriviaExploreScreen(),
          HistoryScreen(onExploreTrivia: () => _selectTab(2)),
        ],
      ),
      bottomNavigationBar: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface(brightness).withValues(alpha: 0.86),
              border: Border(
                top: BorderSide(
                  color: AppColors.divider(brightness),
                  width: 0.8,
                ),
              ),
            ),
            child: NavigationBar(
              height: 68,
              backgroundColor: Colors.transparent,
              elevation: 0,
              indicatorColor: primary.withValues(alpha: 0.14),
              selectedIndex: _currentIndex,
              onDestinationSelected: _selectTab,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded, color: primary),
                  label: 'Beranda',
                ),
                NavigationDestination(
                  icon: const Icon(Icons.style_outlined),
                  selectedIcon: Icon(Icons.style_rounded, color: primary),
                  label: 'Set Kartu',
                ),
                NavigationDestination(
                  icon: const Icon(Icons.public_outlined),
                  selectedIcon: Icon(Icons.public_rounded, color: primary),
                  label: 'Bank Soal',
                ),
                NavigationDestination(
                  icon: const Icon(Icons.bar_chart_outlined),
                  selectedIcon: Icon(Icons.bar_chart_rounded, color: primary),
                  label: 'Riwayat',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
