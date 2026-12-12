import 'package:flutter/material.dart';

import 'dashboard_screen.dart';
import 'legalitas_screen.dart';
import 'pembiayaan_screen.dart';
import 'pembukuan_hub.dart';

/// Navigasi utama: Beranda | Pembukuan | Legalitas | Pembiayaan
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  static final GlobalKey<HomeShellState> shellKey = GlobalKey<HomeShellState>();
  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> {
  int index = 0;
  int _refresh = 0;

  void pindahTab(int i) => setState(() {
        index = i;
        _refresh++;
      });

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(key: ValueKey('dash$_refresh'), onPindahTab: pindahTab),
      const PembukuanHub(),
      const LegalitasScreen(),
      const PembiayaanScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: pindahTab,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Beranda'),
          NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'Pembukuan'),
          NavigationDestination(
              icon: Icon(Icons.verified_outlined),
              selectedIcon: Icon(Icons.verified_rounded),
              label: 'Legalitas'),
          NavigationDestination(
              icon: Icon(Icons.account_balance_outlined),
              selectedIcon: Icon(Icons.account_balance_rounded),
              label: 'Pembiayaan'),
        ],
      ),
    );
  }
}
