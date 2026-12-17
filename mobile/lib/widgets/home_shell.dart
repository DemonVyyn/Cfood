import 'package:flutter/material.dart';

import '../features/home/home_page.dart';
import '../features/customer/order_history/order_history_page.dart';
import '../features/customer/notification/notification_page.dart';
import '../features/customer/profile/profile_page.dart';
import 'curved_bottom_nav.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();

    _pages = [
      HomePage(onProfileTap: () => _onNavTap(3)),
      const OrderHistoryPage(),
      const NotificationPage(),
      ProfilePage(
        onOrdersTap: () => _onNavTap(1),
      ),
    ];
  }

  void _onNavTap(int index) {
    if (index < 0 || index >= _pages.length) return;

    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: CurvedBottomNav(
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
      ),
    );
  }
}
