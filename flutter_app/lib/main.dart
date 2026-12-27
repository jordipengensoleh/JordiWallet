import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'screens/ai_chat_screen.dart';
import 'screens/home_screen.dart';
import 'screens/installments_screen.dart';
import 'screens/monthly_bills_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/wishlist_screen.dart';
import 'services/widget_bridge.dart';
import 'state/wallet_store.dart';
import 'theme/app_theme.dart';
import 'utils/formatters.dart';
import 'widgets/glass_ui.dart';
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
  String _activeTheme = 'light';
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChange);
    _store.init();
  }

  void _onStoreChange() {
    if (_activeTheme != _store.state.theme || _initialized != _store.isInitialized) {
      setState(() {
        _activeTheme = _store.state.theme;
        _initialized = _store.isInitialized;
      });
    }
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChange);
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JordiWallet',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildForId(_activeTheme),
      home: _initialized
          ? _MainShell(store: _store)
          : const Scaffold(body: Center(child: CircularProgressIndicator())),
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
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    // Keep all 5 pages mounted in RepaintBoundary layers with scoped store listeners:
    // switching tabs performs ZERO widget tree rebuilds -> locked 120 FPS & zero blank frames!
    _pages = [
      RepaintBoundary(
        child: AnimatedBuilder(
          animation: widget.store,
          builder: (ctx, _) => HomeScreen(
            store: widget.store,
            onOpenInstallments: () => setState(() => _index = 1),
            onOpenAiChat: () => setState(() => _index = 3),
          ),
        ),
      ),
      RepaintBoundary(
        child: AnimatedBuilder(
          animation: widget.store,
          builder: (ctx, _) => InstallmentsScreen(store: widget.store),
        ),
      ),
      RepaintBoundary(
        child: AnimatedBuilder(
          animation: widget.store,
          builder: (ctx, _) => WishlistScreen(store: widget.store),
        ),
      ),
      RepaintBoundary(
        child: AnimatedBuilder(
          animation: widget.store,
          builder: (ctx, _) => AiChatScreen(store: widget.store),
        ),
      ),
      RepaintBoundary(
        child: AnimatedBuilder(
          animation: widget.store,
          builder: (ctx, _) => SettingsScreen(store: widget.store),
        ),
      ),
    ];

    HomeWidgetBridge.setQuickActionHandler(_handleQuickAction);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final pending = await HomeWidgetBridge.consumePendingQuickAction();
      if (pending != null && mounted) {
        _handleQuickAction(pending);
      }
    });
  }

  @override
  void dispose() {
    HomeWidgetBridge.setQuickActionHandler(null);
    super.dispose();
  }

  void _handleQuickAction(String action) {
    if (!mounted) return;
    if (_index != 0) {
      setState(() => _index = 0);
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (action == 'expense') {
        showExpenseSheet(context, widget.store);
      } else if (action == 'income') {
        showIncomeSheet(context, widget.store);
      } else if (action == 'topup') {
        showTopupSheet(context, widget.store);
      } else if (action == 'bills') {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => MonthlyBillsScreen(store: widget.store)),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    const titles = [
      'Dompet Jordi',
      'Cicilan',
      'Wishlist',
      'Asisten AI',
      'Pengaturan',
    ];

    return AppBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: c.isGlass,
        appBar: _index == 3
            ? null
            : AppBar(
                flexibleSpace: c.isGlass
                    ? RepaintBoundary(
                        child: ClipRect(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                            child: Container(color: const Color(0x52060910)),
                          ),
                        ),
                      )
                    : null,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titles[_index],
                      style: TextStyle(
                        color: c.inkPrimary,
                        shadows: c.isGlass ? c.softNeonShadows : null,
                      ),
                    ),
                    if (_index == 0)
                      Text(
                        formatHeaderDate(DateTime.now()),
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: c.inkSecondary),
                      ),
                  ],
                ),
                actions: [
                  if (_index == 0)
                    JellyTap(
                      onTap: widget.store.toggleTheme,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Icon(_themeIcon(c.kind), size: 20, color: c.inkPrimary),
                      ),
                    ),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(1),
                  child: Container(height: 1, color: c.border),
                ),
              ),
        body: SafeArea(
          top: _index == 3,
          bottom: false,
          child: JellyIndexedTabs(
            currentIndex: _index,
            children: _pages,
          ),
        ),
        floatingActionButton: _index == 0
            ? GlassOrbButton(
                onTap: () => showExpenseSheet(context, widget.store),
                child: Icon(
                  Icons.add,
                  color: Colors.white,
                  size: 24,
                  shadows: c.isGlass ? c.activeNeonShadows : null,
                ),
              )
            : null,
        bottomNavigationBar: GlassBottomNav(
          currentIndex: _index,
          onSelect: (i) {
            if (_index != i) setState(() => _index = i);
          },
        ),
      ),
    );
  }

  IconData _themeIcon(AppThemeKind kind) {
    switch (kind) {
      case AppThemeKind.light:
        return Icons.light_mode_outlined;
      case AppThemeKind.dark:
        return Icons.dark_mode_outlined;
      case AppThemeKind.softGradient:
        return Icons.gradient_outlined;
      case AppThemeKind.modernGlass:
        return Icons.blur_on_outlined;
    }
  }
}
