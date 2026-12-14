import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../explore/explore_screen.dart';
import '../home/home_screen.dart';
import '../create_pin/create_pin_screen.dart';
import '../saved/saved_screen.dart';
import '../profile/profile_screen.dart';

class MainShell extends StatefulWidget {
  final PinwronAppState app;

  const MainShell({super.key, required this.app});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late final PageController _pageController;
  int tab = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == tab) return;
    setState(() => tab = index);
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(app: widget.app, onTab: _selectTab),
      ExploreScreen(app: widget.app),
      CreatePinScreen(app: widget.app),
      SavedScreen(app: widget.app),
      ProfileScreen(app: widget.app),
    ];

    final canPopNestedRoute = Navigator.of(context).canPop();

    return PopScope(
      // A pushed screen (for example Settings) gets Back first.
      // If there is no pushed screen, Back on a non-home tab returns Home.
      // Back on Home exits normally without a confirmation dialog.
      canPop: tab == 0 || canPopNestedRoute,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !canPopNestedRoute && tab != 0 && mounted) {
          _selectTab(0);
        }
      },
      child: Scaffold(
        body: PageView(
          controller: _pageController,
          onPageChanged: (index) => setState(() => tab = index),
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: _selectTab,
          backgroundColor: Theme.of(context).colorScheme.surface,
          indicatorColor: Theme.of(context).colorScheme.primaryContainer,
          elevation: 5,
          height: 68,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Explore',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline),
              selectedIcon: Icon(Icons.add_circle),
              label: 'Create',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_border),
              selectedIcon: Icon(Icons.bookmark),
              label: 'Saved',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
