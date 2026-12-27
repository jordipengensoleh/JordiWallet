import 'package:material_ui/material_ui.dart';
import '../data/wallet_catalog.dart';
import '../state/wallet_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'common_widgets.dart';

// ==========================================================
// 1. WALLET MANAGER SHEET (DOMPETKU, 89 KATALOG, CUSTOM)
// ==========================================================
Future<void> showWalletManagerSheet(BuildContext context, WalletStore store, {int initialTab = 0}) {
  return showAppBottomSheet(context, _WalletManagerSheet(store: store, initialTab: initialTab));
}

class _WalletManagerSheet extends StatefulWidget {
  final WalletStore store;
  final int initialTab;
  const _WalletManagerSheet({required this.store, required this.initialTab});

  @override
  State<_WalletManagerSheet> createState() => _WalletManagerSheetState();
}

class _WalletManagerSheetState extends State<_WalletManagerSheet> {
  late int _tab; // 0 = Dompetku, 1 = Katalog Bank & E-Wallet
  String _filterGroup = 'all';
  final _searchCtrl = TextEditingController();
  final _customNameCtrl = TextEditingController();
  String _customType = 'bank';

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _customNameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return AnimatedBuilder(
      animation: widget.store,
      builder: (ctx, _) {
        final active = widget.store.orderedActiveWalletIds;
        final favs = widget.store.state.favoriteWallets;
        final q = _searchCtrl.text.trim().toLowerCase();
        final filteredCatalog = kIndonesiaWalletCatalog.where((w) {
          if (_filterGroup != 'all' && w.group != _filterGroup) return false;
          if (q.isNotEmpty) {
            return w.name.toLowerCase().contains(q) ||
                w.shortName.toLowerCase().contains(q) ||
                w.badge.toLowerCase().contains(q);
          }
          return true;
        }).toList();

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeader(
              title: 'Kelola dompet & favorit',
              subtitle: '${active.length} aktif · ${favs.length}/$kMaxFavoriteWallets favorit di beranda',
              icon: Icons.account_balance_outlined,
              iconBg: c.brandSoft,
              iconBorder: c.brandBorder,
              iconFg: c.brandInk,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    _segBtn(c, 'Dompetku (${active.length})', _tab == 0, () => setState(() => _tab = 0)),
                    _segBtn(c, 'Katalog (${kIndonesiaWalletCatalog.length})', _tab == 1, () => setState(() => _tab = 1)),
                  ],
                ),
              ),
            ),
            Flexible(
              child: _tab == 0
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                      children: [
                        ...active.map((wid) {
                          final m = widget.store.getWalletMeta(wid);
                          final isFav = favs.contains(wid);
                          final bal = widget.store.walletBalance(wid);
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(12)),
                            child: Row(
                              children: [
                                WalletBadge(meta: m, size: 36),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(m.name, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.inkPrimary), overflow: TextOverflow.ellipsis),
                                      Text('${m.badge} · ${formatRupiah(bal)}', style: kTabular.copyWith(fontSize: 11, color: c.inkSecondary)),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: isFav ? 'Lepas favorit' : 'Pin favorit beranda',
                                  onPressed: () {
                                    final err = widget.store.toggleFavoriteWallet(wid);
                                    if (err != null) showAppSnack(context, err, isWarning: true);
                                  },
                                  icon: Icon(
                                    isFav ? Icons.star : Icons.star_border,
                                    size: 20,
                                    color: isFav ? const Color(0xFFB45309) : c.inkMuted,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Nonaktifkan dompet',
                                  onPressed: () {
                                    final err = widget.store.toggleWalletActive(wid);
                                    if (err != null) showAppSnack(context, err, isError: true);
                                  },
                                  icon: Icon(Icons.remove_circle_outline, size: 19, color: c.dangerInk),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: c.bgCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: c.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Tambah dompet custom', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 6,
                                    child: TextField(
                                      controller: _customNameCtrl,
                                      decoration: const InputDecoration(hintText: 'Nama bank / dompet'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    flex: 4,
                                    child: DropdownButtonFormField<String>(
                                      initialValue: _customType,
                                      items: const [
                                        DropdownMenuItem(value: 'bank', child: Text('Bank', style: TextStyle(fontSize: 12))),
                                        DropdownMenuItem(value: 'ewallet', child: Text('E-Wallet', style: TextStyle(fontSize: 12))),
                                        DropdownMenuItem(value: 'cash', child: Text('Tunai', style: TextStyle(fontSize: 12))),
                                      ],
                                      onChanged: (v) => setState(() => _customType = v ?? 'bank'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: () {
                                    final err = widget.store.addCustomWallet(name: _customNameCtrl.text, type: _customType);
                                    if (err != null) {
                                      showAppSnack(context, err, isError: true);
                                    } else {
                                      _customNameCtrl.clear();
                                      showAppSnack(context, 'Dompet custom ditambahkan.');
                                    }
                                  },
                                  child: const Text('Tambah dompet custom'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                          child: Column(
                            children: [
                              TextField(
                                controller: _searchCtrl,
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(Icons.search, size: 18),
                                  hintText: 'Cari BCA, GoPay, SeaBank, BJB...',
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                              const SizedBox(height: 8),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (final f in const [
                                      ('all', 'Semua'),
                                      ('ewallet', 'E-Wallet'),
                                      ('digital', 'Bank Digital'),
                                      ('bank', 'Bank Umum'),
                                      ('bpd', 'BPD'),
                                    ])
                                      Padding(
                                        padding: const EdgeInsets.only(right: 6),
                                        child: ChoiceChip(
                                          label: Text(f.$2, style: const TextStyle(fontSize: 12)),
                                          selected: _filterGroup == f.$1,
                                          onSelected: (_) => setState(() => _filterGroup = f.$1),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                            itemCount: filteredCatalog.length,
                            itemBuilder: (_, i) {
                              final w = filteredCatalog[i];
                              final isActive = widget.store.state.activeWallets.contains(w.id);
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(12)),
                                child: Row(
                                  children: [
                                    WalletBadge(meta: w, size: 34),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(w.name, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.inkPrimary), overflow: TextOverflow.ellipsis),
                                          Text(w.badge, style: TextStyle(fontSize: 11, color: c.inkSecondary)),
                                        ],
                                      ),
                                    ),
                                    isActive
                                        ? OutlinedButton(
                                            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 34), padding: const EdgeInsets.symmetric(horizontal: 12)),
                                            onPressed: () {
                                              final err = widget.store.toggleWalletActive(w.id);
                                              if (err != null) showAppSnack(context, err, isError: true);
                                            },
                                            child: const Text('Aktif', style: TextStyle(fontSize: 12)),
                                          )
                                        : FilledButton(
                                            style: FilledButton.styleFrom(minimumSize: const Size(0, 34), padding: const EdgeInsets.symmetric(horizontal: 12)),
                                            onPressed: () => widget.store.toggleWalletActive(w.id),
                                            child: const Text('Tambah', style: TextStyle(fontSize: 12)),
                                          ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _segBtn(AppColors c, String text, bool active, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? const Color(0xFF0B6E4F) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              color: active ? Colors.white : c.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================================
// 2. TARGET TABUNGAN SHEET
// ==========================================================
Future<void> showSavingsTargetSheet(BuildContext context, WalletStore store) {
  return showAppBottomSheet(context, _SavingsTargetSheet(store: store));
}

class _SavingsTargetSheet extends StatefulWidget {
  final WalletStore store;
  const _SavingsTargetSheet({required this.store});

  @override
  State<_SavingsTargetSheet> createState() => _SavingsTargetSheetState();
}

class _SavingsTargetSheetState extends State<_SavingsTargetSheet> {
  late String _walletId;
  late TextEditingController _targetCtrl;

  @override
  void initState() {
    super.initState();
    _walletId = widget.store.savingsWalletId;
    _targetCtrl = TextEditingController(
      text: formatRupiah(widget.store.state.savings.monthlyTarget, includePrefix: false),
    );
  }

  @override
  void dispose() {
    _targetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final ids = widget.store.orderedActiveWalletIds;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetHeader(
          title: 'Atur target tabungan',
          subtitle: 'Pilih dompet tabungan utama dan target bulanan',
          icon: Icons.savings_outlined,
          iconBg: c.brandSoft,
          iconBorder: c.brandBorder,
          iconFg: c.brandInk,
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('1. Dompet tabungan utama', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _walletId,
                items: ids
                    .map((id) => DropdownMenuItem(
                          value: id,
                          child: Text('${widget.store.getWalletMeta(id).name} (${formatRupiah(widget.store.walletBalance(id))})',
                              style: const TextStyle(fontSize: 13)),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _walletId = v);
                },
              ),
              const SizedBox(height: 16),
              RupiahField(
                controller: _targetCtrl,
                label: '2. Target menabung per bulan (Rp)',
                presets: const [250000, 500000, 1000000],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    widget.store.updateSavingsConfig(
                      walletId: _walletId,
                      monthlyTarget: parseRupiah(_targetCtrl.text),
                    );
                    Navigator.of(context).pop();
                    showAppSnack(context, 'Target tabungan diperbarui.');
                  },
                  child: const Text('Simpan target'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ==========================================================
// 3. DETAIL TABUNGAN & TABUNGAN TERPAKAI SHEET
// ==========================================================
Future<void> showSavingsDetailSheet(BuildContext context, WalletStore store) {
  return showAppBottomSheet(context, _SavingsDetailSheet(store: store));
}

class _SavingsDetailSheet extends StatefulWidget {
  final WalletStore store;
  const _SavingsDetailSheet({required this.store});

  @override
  State<_SavingsDetailSheet> createState() => _SavingsDetailSheetState();
}

class _SavingsDetailSheetState extends State<_SavingsDetailSheet> {
  final _useAmountCtrl = TextEditingController();
  final _useReasonCtrl = TextEditingController();
  String _useMode = 'unlock_only';

  @override
  void dispose() {
    _useAmountCtrl.dispose();
    _useReasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return AnimatedBuilder(
      animation: widget.store,
      builder: (ctx, _) {
        final sm = widget.store.getSavingsMetrics();
        final hist = widget.store.state.savings.history;
        final used = sm.usedHistory;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeader(
              title: 'Detail tabungan',
              subtitle: 'Dompet tabungan: ${sm.savingsWalletName}',
              icon: Icons.shield_outlined,
              iconBg: c.brandSoft,
              iconBorder: c.brandBorder,
              iconFg: c.brandInk,
            ),
            Flexible(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _miniStat(c, 'Tabungan saat ini', formatRupiah(sm.accumulated), c.brandInk),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _miniStat(c, 'Total terpakai', formatRupiah(sm.totalUsed), c.dangerInk),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (sm.accumulated > 0) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Catat tabungan terpakai', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                          const SizedBox(height: 8),
                          RupiahField(controller: _useAmountCtrl, label: 'Nominal terpakai (Rp)'),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _useReasonCtrl,
                            decoration: const InputDecoration(hintText: 'Alasan (darurat, servis motor)'),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            initialValue: _useMode,
                            items: const [
                              DropdownMenuItem(value: 'unlock_only', child: Text('Lepas kunci tabungan saja', style: TextStyle(fontSize: 12))),
                              DropdownMenuItem(value: 'deduct_wallet', child: Text('Potong saldo dompet juga', style: TextStyle(fontSize: 12))),
                            ],
                            onChanged: (v) => setState(() => _useMode = v ?? 'unlock_only'),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton(
                                  style: FilledButton.styleFrom(backgroundColor: c.danger),
                                  onPressed: () {
                                    final err = widget.store.useCurrentSavings(
                                      amount: parseRupiah(_useAmountCtrl.text),
                                      reason: _useReasonCtrl.text,
                                      mode: _useMode,
                                    );
                                    if (err != null) {
                                      showAppSnack(context, err, isError: true);
                                    } else {
                                      _useAmountCtrl.clear();
                                      _useReasonCtrl.clear();
                                      showAppSnack(context, 'Tabungan terpakai tercatat.');
                                    }
                                  },
                                  child: const Text('Catat terpakai'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                onPressed: () async {
                                  final ok = await showConfirmDialog(
                                    context,
                                    title: 'Kosongkan tabungan saat ini?',
                                    message: 'Tabungan (${formatRupiah(sm.accumulated)}) akan dicatat sebagai terpakai penuh. Saldo asli di ${sm.savingsWalletName} tidak dihapus.',
                                    confirmLabel: 'Tandai terpakai',
                                  );
                                  if (ok) {
                                    widget.store.clearCurrentSavingsAsUsed();
                                    if (context.mounted) showAppSnack(context, 'Tabungan ditandai terpakai.');
                                  }
                                },
                                child: const Text('Hapus penuh'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text('Riwayat bulan terkunci (${hist.length})', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.inkSecondary)),
                  const SizedBox(height: 8),
                  if (hist.isEmpty)
                    Text('Belum ada bulan tabungan yang dikunci.', style: TextStyle(fontSize: 12, color: c.inkMuted))
                  else
                    ...hist.map((h) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(10)),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(h.monthName, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                                    Text(formatMediumDate(h.achievedAt), style: TextStyle(fontSize: 11, color: c.inkSecondary)),
                                  ],
                                ),
                              ),
                              Text('+${formatRupiah(h.amount)}', style: kTabular.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: c.brandInk)),
                              IconButton(
                                icon: Icon(Icons.delete_outline, size: 18, color: c.dangerInk),
                                onPressed: () => widget.store.deleteSavingsHistoryItem(h.id),
                              ),
                            ],
                          ),
                        )),
                  const SizedBox(height: 12),
                  Text('Riwayat tabungan terpakai (${used.length})', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.inkSecondary)),
                  const SizedBox(height: 8),
                  if (used.isEmpty)
                    Text('Belum ada tabungan yang terpakai.', style: TextStyle(fontSize: 12, color: c.inkMuted))
                  else
                    ...used.map((u) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(10)),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(u.reason, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.inkPrimary)),
                                    Text('${formatMediumDate(u.date)} · -${formatRupiah(u.amount)}', style: kTabular.copyWith(fontSize: 11, color: c.dangerInk)),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  widget.store.undoUsedSavingsItem(u.id);
                                  showAppSnack(context, 'Tabungan dikembalikan.');
                                },
                                child: const Text('Undo'),
                              ),
                            ],
                          ),
                        )),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _miniStat(AppColors c, String label, String val, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: c.inkSecondary)),
          const SizedBox(height: 4),
          Text(val, style: kTabular.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}
