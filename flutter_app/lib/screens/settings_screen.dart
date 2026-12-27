import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../services/gemini_service.dart';
import '../services/widget_bridge.dart';
import '../state/wallet_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';
import '../widgets/glass_ui.dart';
import '../widgets/wallet_savings_sheets.dart';

class SettingsScreen extends StatefulWidget {
  final WalletStore store;
  const SettingsScreen({super.key, required this.store});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _geminiKeyCtrl = TextEditingController();
  final _sbEmailCtrl = TextEditingController();
  final _sbPassCtrl = TextEditingController();
  final _restoreJsonCtrl = TextEditingController();
  bool _obscureGemini = true;
  bool _obscureSbPass = true;
  bool _showRestoreBox = false;

  @override
  void initState() {
    super.initState();
    _geminiKeyCtrl.text = widget.store.geminiApiKey;
  }

  @override
  void dispose() {
    _geminiKeyCtrl.dispose();
    _sbEmailCtrl.dispose();
    _sbPassCtrl.dispose();
    _restoreJsonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final s = widget.store;
    final session = s.supabaseSession;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        // 1. Appearance (4 Themes) & Wallets
        _sectionCard(
          c,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tema tampilan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.inkPrimary)),
              const SizedBox(height: 2),
              Text(
                'Aktif: ${AppThemeKind.fromId(s.state.theme).label} · ${AppThemeKind.fromId(s.state.theme).subtitle}',
                style: TextStyle(fontSize: 12, color: c.inkSecondary),
              ),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 2.35,
                children: AppThemeKind.values.map((kind) {
                  final sel = s.state.theme == kind.id;
                  return SelectableCardBox(
                    selected: sel,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    onTap: () {
                      s.setTheme(kind.id);
                      showAppSnack(context, 'Tema diubah ke ${kind.label}.');
                    },
                    child: Row(
                      children: [
                        _themeSwatch(kind),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                kind.label,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: c.isGlass ? (sel ? Colors.white : c.inkInactive) : c.inkPrimary,
                                  shadows: (c.isGlass && sel) ? c.activeNeonShadows : null,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                kind.subtitle,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: c.isGlass ? (sel ? const Color(0xFFDCE6F7) : c.inkMuted) : c.inkSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => showWalletManagerSheet(context, s),
                  icon: const Icon(Icons.account_balance_outlined, size: 18),
                  label: const Text('Kelola bank, e-wallet & 4 favorit'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2. Home Screen Widget Auto-Carousel & 4 Styles
        _sectionCard(
          c,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Widget layar utama', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                  TonePill(text: 'Carousel 4 slide', bg: c.brandSoft, border: c.brandBorder, fg: c.brandInk),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Geser manual antar 4 slide (Saldo, 4 Favorit, Cicilan, Arus Kas) lewat tombol ‹ / ›, atau tekan + di widget untuk sub-menu catatan cepat (Pengeluaran, Pemasukan, Tambah Saldo).',
                style: TextStyle(fontSize: 12, height: 1.4, color: c.inkSecondary),
              ),
              const SizedBox(height: 12),
              Text(
                s.widgetStyle == 'auto'
                    ? 'Gaya warna widget · Mengikuti tema (${AppThemeKind.fromId(s.state.theme).label})'
                    : 'Gaya warna widget',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary),
              ),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
                childAspectRatio: 2.6,
                children: [
                  for (final opt in const [
                    ('auto', 'Ikuti tema'),
                    ('light', 'Terang'),
                    ('dark', 'Gelap'),
                    ('soft_gradient', 'Gradien'),
                    ('modern_glass', 'Glass'),
                    ('emerald', 'Emerald'),
                  ])
                    SelectableCardBox(
                      selected: s.widgetStyle == opt.$1,
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                      onTap: () {
                        s.setWidgetStyle(opt.$1);
                        showAppSnack(
                          context,
                          opt.$1 == 'auto'
                              ? 'Widget diatur mengikuti tema aktif (${AppThemeKind.fromId(s.state.theme).label}).'
                              : 'Gaya widget diubah ke ${opt.$2}.',
                        );
                      },
                      child: Center(
                        child: Text(
                          opt.$2,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: s.widgetStyle == opt.$1
                                ? (c.isGlass ? Colors.white : c.brandInk)
                                : (c.isGlass ? c.inkInactive : c.inkPrimary),
                            shadows: (c.isGlass && s.widgetStyle == opt.$1) ? c.activeNeonShadows : null,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await s.syncHomeWidget();
                    if (context.mounted) showAppSnack(context, 'Data widget layar utama diperbarui.');
                  },
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Segarkan widget sekarang'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await HomeWidgetBridge.requestNotificationPermission();
                    await s.syncDueReminders();
                    if (context.mounted) showAppSnack(context, 'Pengingat notifikasi H-3 & jatuh tempo disinkronkan.');
                  },
                  icon: const Icon(Icons.notifications_active_outlined, size: 16),
                  label: const Text('Aktifkan notifikasi pengingat jatuh tempo'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3. Gemini API Key (permanently locked to Gemini 3.8 Flash)
        _sectionCard(
          c,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Gemini API Key', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                  TonePill(
                    text: s.geminiApiKey.isNotEmpty ? 'Aktif' : 'Belum diisi',
                    bg: s.geminiApiKey.isNotEmpty ? c.brandSoft : c.bgSubtle,
                    border: s.geminiApiKey.isNotEmpty ? c.brandBorder : c.border,
                    fg: s.geminiApiKey.isNotEmpty ? c.brandInk : c.inkSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Tempel API Key gratis dari aistudio.google.com agar Asisten AI bisa membaca saldo, tabungan, dan cicilanmu.',
                style: TextStyle(fontSize: 12, color: c.inkSecondary),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _geminiKeyCtrl,
                obscureText: _obscureGemini,
                decoration: InputDecoration(
                  hintText: 'AIzaSy...',
                  suffixIcon: IconButton(
                    icon: Icon(_obscureGemini ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18),
                    onPressed: () => setState(() => _obscureGemini = !_obscureGemini),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Model aktif', style: TextStyle(fontSize: 12, color: c.inkSecondary)),
                          Text(kGeminiModelLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () {
                      s.saveGeminiApiKey(_geminiKeyCtrl.text);
                      showAppSnack(context, 'Pengaturan Gemini API Key tersimpan.');
                    },
                    child: const Text('Simpan'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 4. Backup Otomatis Cloud (Supabase)
        _sectionCard(
          c,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Backup cloud otomatis', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                  _cloudBadge(c, s),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                session == null
                    ? 'Masuk dengan akun pribadimu (sama seperti versi HTML) untuk sinkronisasi otomatis ke Supabase.'
                    : (s.autoBackupEnabled
                        ? 'Perubahan data tersimpan lokal dulu, lalu disinkronkan otomatis ke Supabase.'
                        : 'Sinkronisasi otomatis nonaktif. Gunakan tombol di bawah untuk backup manual.'),
                style: TextStyle(fontSize: 12, color: c.inkSecondary),
              ),
              const SizedBox(height: 12),
              if (session == null) ...[
                TextField(
                  controller: _sbEmailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(hintText: 'Email akun backup'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _sbPassCtrl,
                  obscureText: _obscureSbPass,
                  decoration: InputDecoration(
                    hintText: 'Kata sandi (minimal 6 karakter)',
                    suffixIcon: IconButton(
                      icon: Icon(_obscureSbPass ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18),
                      onPressed: () => setState(() => _obscureSbPass = !_obscureSbPass),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: s.isCloudAuthBusy ? null : _handleSignIn,
                        child: const Text('Masuk'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: s.isCloudAuthBusy ? null : _handleSignUp,
                        child: const Text('Daftar akun'),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(session.email, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.inkPrimary), overflow: TextOverflow.ellipsis),
                          ),
                          TextButton(
                            onPressed: () async {
                              await s.signOutSupabase();
                              if (context.mounted) showAppSnack(context, 'Keluar dari backup cloud. Data lokal tetap aman.');
                            },
                            child: Text('Keluar', style: TextStyle(color: c.dangerInk, fontSize: 12)),
                          ),
                        ],
                      ),
                      Text(formatCloudTimestamp(s.lastCloudBackupAt), style: kTabular.copyWith(fontSize: 11, color: c.inkSecondary)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Backup otomatis saat data berubah', style: TextStyle(fontSize: 13, color: c.inkPrimary)),
                  value: s.autoBackupEnabled,
                  onChanged: s.setAutoBackupEnabled,
                ),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: s.isCloudAuthBusy
                            ? null
                            : () async {
                                final err = await s.pushBackupToCloud(silent: false);
                                if (context.mounted) {
                                  showAppSnack(context, err ?? 'Backup tersimpan ke Supabase.', isError: err != null);
                                }
                              },
                        child: const Text('Backup sekarang'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: s.isCloudAuthBusy ? null : _handleRestoreCloud,
                        child: const Text('Pulihkan cloud'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 5. CSV & JSON Backup
        _sectionCard(
          c,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ekspor CSV & cadangan JSON', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.inkPrimary)),
              const SizedBox(height: 4),
              Text('Format JSON 100% kompatibel dengan versi HTML lama.', style: TextStyle(fontSize: 12, color: c.inkSecondary)),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    if (s.state.transactions.isEmpty) {
                      showAppSnack(context, 'Belum ada transaksi untuk diekspor.', isWarning: true);
                      return;
                    }
                    Clipboard.setData(ClipboardData(text: s.buildCsvReport()));
                    showAppSnack(context, 'Laporan CSV disalin ke clipboard.');
                  },
                  icon: const Icon(Icons.table_chart_outlined, size: 16),
                  label: const Text('Salin laporan transaksi (.CSV)'),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: s.exportStateJson()));
                        showAppSnack(context, 'Backup JSON disalin ke clipboard.');
                      },
                      child: const Text('Salin JSON'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _showRestoreBox = !_showRestoreBox),
                      child: const Text('Pulihkan JSON'),
                    ),
                  ),
                ],
              ),
              if (_showRestoreBox) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _restoreJsonCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Tempel kode JSON cadangan di sini'),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final err = s.restoreFromJson(_restoreJsonCtrl.text);
                      if (err != null) {
                        showAppSnack(context, err, isError: true);
                      } else {
                        _restoreJsonCtrl.clear();
                        setState(() => _showRestoreBox = false);
                        showAppSnack(context, 'Data berhasil dipulihkan dari JSON.');
                      }
                    },
                    child: const Text('Terapkan backup JSON'),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 6. Demo & Reset
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  s.loadDemoData();
                  showAppSnack(context, 'Data demo dimuat.');
                },
                child: const Text('Muat data demo'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: c.danger),
                onPressed: () async {
                  final ok = await showConfirmDialog(
                    context,
                    title: 'Reset semua saldo ke Rp 0?',
                    message: 'Seluruh saldo, transaksi, tabungan, wishlist, dan cicilan akan dikosongkan. Daftar dompet aktif tetap dipertahankan.',
                    confirmLabel: 'Reset semua',
                  );
                  if (ok) {
                    s.resetAllData();
                    if (context.mounted) showAppSnack(context, 'Semua saldo dan riwayat direset ke Rp 0.');
                  }
                },
                child: const Text('Reset semua Rp 0'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _cloudBadge(AppColors c, WalletStore s) {
    if (s.supabaseSession == null) {
      return TonePill(text: 'Belum masuk', bg: c.bgSubtle, border: c.border, fg: c.inkSecondary);
    }
    if (s.cloudSyncStatus == 'syncing') {
      return TonePill(text: 'Menyinkronkan', bg: c.amberSoft, border: c.amberBorder, fg: c.amberInk);
    }
    if (s.cloudSyncStatus == 'error') {
      return TonePill(text: 'Gagal sinkron', bg: c.dangerSoft, border: c.dangerBorder, fg: c.dangerInk);
    }
    return TonePill(
      text: s.autoBackupEnabled ? 'Aktif' : 'Manual',
      bg: s.autoBackupEnabled ? c.brandSoft : c.bgSubtle,
      border: s.autoBackupEnabled ? c.brandBorder : c.border,
      fg: s.autoBackupEnabled ? c.brandInk : c.inkSecondary,
    );
  }

  Future<void> _handleSignIn() async {
    final res = await widget.store.signInSupabase(_sbEmailCtrl.text, _sbPassCtrl.text);
    if (!mounted) return;
    if (res.error != null) {
      showAppSnack(context, res.error!, isError: true);
      return;
    }
    _sbPassCtrl.clear();
    if (res.existingCloudToRestore != null) {
      final ok = await showConfirmDialog(
        context,
        title: 'Pulihkan backup dari cloud?',
        message: 'Ditemukan cadangan Supabase (${formatCloudTimestamp(res.existingCloudToRestore!.updatedAt)}). Pulihkan sekarang ke HP ini?',
        confirmLabel: 'Pulihkan',
        isDanger: false,
      );
      if (ok && mounted) {
        final err = widget.store.applyCloudBackup(res.existingCloudToRestore!);
        showAppSnack(context, err ?? 'Data berhasil dipulihkan dari Supabase.', isError: err != null);
      }
    } else if (res.pushedInitial) {
      showAppSnack(context, 'Terhubung ke Supabase dan backup awal tersimpan.');
    } else {
      showAppSnack(context, 'Terhubung ke Supabase. Data cloud lama tetap aman.');
    }
  }

  Future<void> _handleSignUp() async {
    if (_sbPassCtrl.text.length < 6) {
      showAppSnack(context, 'Kata sandi minimal 6 karakter.', isError: true);
      return;
    }
    final res = await widget.store.signUpSupabase(_sbEmailCtrl.text, _sbPassCtrl.text);
    if (!mounted) return;
    if (res.error != null) {
      showAppSnack(context, res.error!, isError: true);
    } else if (res.needsConfirmation) {
      showAppSnack(context, 'Akun dibuat. Cek email konfirmasi dari Supabase lalu klik Masuk.');
    } else {
      _sbPassCtrl.clear();
      showAppSnack(context, 'Akun dibuat dan terhubung ke Supabase.');
    }
  }

  Future<void> _handleRestoreCloud() async {
    final res = await widget.store.fetchCloudBackup();
    if (!mounted) return;
    if (res.error != null || res.row == null) {
      showAppSnack(context, res.error ?? 'Belum ada cadangan cloud.', isError: true);
      return;
    }
    final ok = await showConfirmDialog(
      context,
      title: 'Pulihkan data dari cloud?',
      message: 'Data lokal saat ini akan diganti dengan cadangan Supabase (${formatCloudTimestamp(res.row!.updatedAt)}).',
      confirmLabel: 'Pulihkan',
    );
    if (ok && mounted) {
      final err = widget.store.applyCloudBackup(res.row!);
      showAppSnack(context, err ?? 'Data berhasil dipulihkan dari Supabase.', isError: err != null);
    }
  }

  Widget _themeSwatch(AppThemeKind kind) {
    switch (kind) {
      case AppThemeKind.light:
        return Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: const Color(0xFFF2F6F4),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF0B6E4F), width: 2.5),
          ),
        );
      case AppThemeKind.dark:
        return Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: const Color(0xFF0B1614),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF10B981), width: 2.5),
          ),
        );
      case AppThemeKind.softGradient:
        return Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFFCDE9DF), Color(0xFFD8E4F2), Color(0xFFF1E3D8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: const Color(0xFF1A7F64), width: 1.5),
          ),
        );
      case AppThemeKind.modernGlass:
        return Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFF2B3245), Color(0xFF0A0D14)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: Colors.white, width: 1.8),
            boxShadow: const [BoxShadow(color: Color(0x88FFFFFF), blurRadius: 8)],
          ),
        );
    }
  }

  Widget _sectionCard(AppColors c, {required Widget child}) {
    return GlassCard(child: child);
  }
}
