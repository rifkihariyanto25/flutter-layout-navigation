import 'package:material_ui/material_ui.dart';

import 'pages/history_page.dart';
import 'pages/home_page.dart';

void main() => runApp(const ToeflApp());

class ToeflApp extends StatelessWidget {
  const ToeflApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catatan TOEFL',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF4839EB)),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Tombol kembali membawa ke Beranda dulu, baru menutup aplikasi
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _tab = 0);
      },
      child: Scaffold(
        // IndexedStack menjaga posisi gulir tiap tab
        body: IndexedStack(
          index: _tab,
          children: const [HomePage(), HistoryPage()],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (tab) => setState(() => _tab = tab),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
            NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
          ],
        ),
      ),
    );
  }
}
