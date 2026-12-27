import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'screens/ai_chat_screen.dart';
import 'screens/home_screen.dart';
import 'screens/installments_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/wishlist_screen.dart';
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
          theme: AppTheme.buildForId(_store.state.theme),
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

    Widget currentScreen;
    switch (_index) {
      case 0:
        currentScreen = HomeScreen(
          key: const ValueKey('tab_home'),
          store: widget.store,
          onOpenInstallments: () => setState(() => _index = 1),
          onOpenAiChat: () => setState(() => _index = 3),
        );
        break;
      case 1:
        currentScreen = InstallmentsScreen(key: const ValueKey('tab_inst'), store: widget.store);
        break;
      case 2:
        currentScreen = WishlistScreen(key: const ValueKey('tab_wish'), store: widget.store);
        break;
      case 3:
        currentScreen = AiChatScreen(key: const ValueKey('tab_ai'), store: widget.store);
        break;
      default:
        currentScreen = SettingsScreen(key: const ValueKey('tab_settings'), store: widget.store);
    }

    return AppBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: c.isGlass,
        appBar: _index == 3
            ? null
            : AppBar(
                flexibleSpace: c.isGlass
                    ? ClipRect(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                          child: Container(color: const Color(0x66090C12)),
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
                        shadows: c.isGlass ? const [Shadow(color: Color(0x66FFFFFF), blurRadius: 8)] : null,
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
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOutBack,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.965, end: 1.0).animate(animation),
                  child: child,
                ),
              );
            },
            child: currentScreen,
          ),
        ),
        floatingActionButton: _index == 0
            ? JellyTap(
                onTap: () => showExpenseSheet(context, widget.store),
                child: c.isGlass
                    ? ClipOval(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0x52FFFFFF), Color(0x21FFFFFF), Color(0x260F172A)],
                              ),
                              border: Border.all(color: const Color(0xB3FFFFFF), width: 1.25),
                              boxShadow: const [
                                BoxShadow(color: Color(0x47FFFFFF), blurRadius: 18),
                              ],
                            ),
                            child: Icon(Icons.add, color: Colors.white, size: 24, shadows: c.activeNeonShadows),
                          ),
                        ),
                      )
                    : Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: c.brand,
                          shape: BoxShape.circle,
                          boxShadow: const [
                            BoxShadow(color: Color(0x400A5C44), blurRadius: 14, offset: Offset(0, 6)),
                          ],
                        ),
                        child: const Icon(Icons.add, color: Colors.white, size: 24),
                      ),
              )
            : null,
        bottomNavigationBar: GlassBottomNav(
          currentIndex: _index,
          onSelect: (i) => setState(() => _index = i),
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
