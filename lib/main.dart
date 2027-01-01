import 'package:material_ui/material_ui.dart';

import 'app_store.dart';
import 'pages/history_page.dart';
import 'pages/home_page.dart';
import 'pages/profile_page.dart';
import 'pages/progress_page.dart';
import 'pages/result_form_page.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ToeflApp(store: AppStore.open()));
}

class ToeflApp extends StatelessWidget {
  const ToeflApp({super.key, required this.store});

  final Future<AppStore> store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TOEFL Tracker',
      debugShowCheckedModeBanner: false,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('id')],
      home: FutureBuilder(
        future: store,
        builder: (context, snapshot) {
          if (snapshot.data case final store?) return MainShell(store: store);
          return Scaffold(
            body: Center(
              child: snapshot.hasError
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Catatanmu tidak bisa dibaca. Datanya tidak dihapus. '
                        'Tutup aplikasi, lalu buka lagi.',
                        textAlign: TextAlign.center,
                      ),
                    )
                  : const CircularProgressIndicator(),
            ),
          );
        },
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.store});

  final AppStore store;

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
        body: ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) => IndexedStack(
            index: _tab,
            children: [
              HomePage(
                store: widget.store,
                onSetTarget: () => setState(() => _tab = 3),
              ),
              HistoryPage(store: widget.store),
              ProgressPage(store: widget.store),
              ProfilePage(store: widget.store),
            ],
          ),
        ),
        // Di tab Profil tombol ini akan menutupi tombol Simpan
        floatingActionButton: _tab == 3
            ? null
            : FloatingActionButton.extended(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => ResultFormPage(store: widget.store),
                  ),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Catat tes'),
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
            NavigationDestination(
              icon: Icon(Icons.show_chart),
              label: 'Grafik',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
