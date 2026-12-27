import 'package:material_ui/material_ui.dart';
import 'screens/ai_chat_screen.dart';
import 'screens/home_screen.dart';
import 'screens/installments_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/wishlist_screen.dart';
import 'state/wallet_store.dart';
import 'theme/app_theme.dart';
import 'utils/formatters.dart';
import 'widgets/transaction_sheets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const JordiWalletApp());
}

class JordiWalletApp extends StatefulWidget {
  const JordiWalletApp({super.key});

  @override
  State<JordiWalletApp> createState() => _JordiWalletAppState();
}

class _JordiWalletAppState extends State<JordiWalletApp> {
  final WalletStore _store = WalletStore();

  @override
  void initState() {
    super.initState();
    _store.init();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        return MaterialApp(
          title: 'JordiWallet',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(Brightness.light),
          darkTheme: AppTheme.build(Brightness.dark),
          themeMode: _store.themeMode,
          home: _store.isInitialized
              ? _MainShell(store: _store)
              : const Scaffold(body: Center(child: CircularProgressIndicator())),
        );
      },
    );
  }
}

class _MainShell extends StatefulWidget {
  final WalletStore store;
  const _MainShell({required this.store});

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final titles = [
      'Dompet Jordi',
      'Cicilan',
      'Wishlist',
      'Asisten AI',
      'Pengaturan',
    ];

    return Scaffold(
      appBar: _index == 3
          ? null
          : AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titles[_index]),
                  if (_index == 0)
                    Text(
                      formatHeaderDate(DateTime.now()),
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: c.inkSecondary),
                    ),
                ],
              ),
              actions: [
                if (_index == 0) ...[
                  IconButton(
                    tooltip: 'Ganti tema',
                    onPressed: widget.store.toggleTheme,
                    icon: Icon(
                      widget.store.state.theme == 'dark' ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                      size: 20,
                    ),
                  ),
                ],
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(height: 1, color: c.border),
              ),
            ),
      body: SafeArea(
        top: _index == 3,
        child: IndexedStack(
          index: _index,
          children: [
            HomeScreen(
              store: widget.store,
              onOpenInstallments: () => setState(() => _index = 1),
              onOpenAiChat: () => setState(() => _index = 3),
            ),
            InstallmentsScreen(store: widget.store),
            WishlistScreen(store: widget.store),
            AiChatScreen(store: widget.store),
            SettingsScreen(store: widget.store),
          ],
        ),
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF0B6E4F),
              foregroundColor: Colors.white,
              elevation: 2,
              onPressed: () => showExpenseSheet(context, widget.store),
              tooltip: 'Catat pengeluaran',
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.bgCard,
          border: Border(top: BorderSide(color: c.border)),
        ),
        child: NavigationBar(
          height: 64,
          backgroundColor: c.bgCard,
          indicatorColor: c.brandSoft,
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
            NavigationDestination(icon: Icon(Icons.credit_card_outlined), selectedIcon: Icon(Icons.credit_card), label: 'Cicilan'),
            NavigationDestination(icon: Icon(Icons.card_giftcard_outlined), selectedIcon: Icon(Icons.card_giftcard), label: 'Wishlist'),
            NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: 'AI'),
            NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Setelan'),
          ],
        ),
      ),
    );
  }
}
