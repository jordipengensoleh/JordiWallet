import 'package:material_ui/material_ui.dart';
import '../models/wallet_models.dart';
import '../services/widget_bridge.dart';
import '../state/wallet_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';
import '../widgets/glass_ui.dart';

class MonthlyBillIconOption {
  final String key;
  final String label;
  final IconData icon;
  const MonthlyBillIconOption(this.key, this.label, this.icon);
}

const List<MonthlyBillIconOption> kMonthlyBillIcons = [
  MonthlyBillIconOption('bolt', 'Listrik', Icons.bolt_outlined),
  MonthlyBillIconOption('water', 'Air', Icons.water_drop_outlined),
  MonthlyBillIconOption('bpjs', 'BPJS', Icons.health_and_safety_outlined),
  MonthlyBillIconOption('jht', 'JHT', Icons.shield_outlined),
  MonthlyBillIconOption('oli', 'Oli / Servis', Icons.build_outlined),
  MonthlyBillIconOption('wifi', 'Internet', Icons.wifi_outlined),
  MonthlyBillIconOption('bill', 'Lainnya', Icons.receipt_long_outlined),
];

IconData monthlyBillIconData(String key) {
  for (final opt in kMonthlyBillIcons) {
    if (opt.key == key) return opt.icon;
  }
  return Icons.receipt_long_outlined;
}

class MonthlyBillsScreen extends StatelessWidget {
  final WalletStore store;
  const MonthlyBillsScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (ctx, _) {
        final c = AppColors.of(ctx);
        final summary = store.getMonthlyBillsSummary();
        final monthLabel = monthKeyToLabel(summary.monthKey);
        final progress = summary.totalCount > 0 ? summary.paidCount / summary.totalCount : 0.0;

        return AppBackdrop(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: Text(
                'Tagihan bulanan',
                style: TextStyle(
                  color: c.inkPrimary,
                  shadows: c.isGlass ? c.softNeonShadows : null,
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(height: 1, color: c.border),
              ),
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                // 1. Monthly Summary Card
                GlassCard(
                  softRim: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Pengeluaran tetap $monthLabel',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: c.isGlass ? Colors.white : c.inkPrimary,
                              shadows: c.isGlass ? c.softNeonShadows : null,
                            ),
                          ),
                          Text(
                            '${summary.paidCount}/${summary.totalCount} lunas',
                            style: kTabular.copyWith(fontSize: 12, color: c.inkSecondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _metricTile(
                              c,
                              'Sudah dibayar bulan ini',
                              store.displayMoney(summary.paidAmountThisMonth),
                              c.brandInk,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _metricTile(
                              c,
                              'Estimasi belum bayar',
                              store.displayMoney(summary.unpaidEstimateThisMonth),
                              summary.unpaidEstimateThisMonth > 0 ? c.amberInk : c.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          backgroundColor: c.bgSubtle,
                          color: c.brand,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _openFormSheet(ctx),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Tambah pengeluaran'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 2. Tagihan Bulan Ini (Belum Dibayar)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tagihan bulan ini',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.inkPrimary),
                    ),
                    Text(
                      summary.unpaidCount == 0 ? 'Semua selesai' : '${summary.unpaidCount} belum dibayar',
                      style: kTabular.copyWith(
                        fontSize: 12,
                        color: summary.unpaidCount == 0 ? c.brandInk : c.inkSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                if (summary.totalCount == 0)
                  GlassCard(
                    softRim: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'Belum ada daftar tagihan bulanan. Ketuk Tambah pengeluaran di atas.',
                          style: TextStyle(fontSize: 12, color: c.inkMuted),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  )
                else if (summary.unpaidItems.isEmpty)
                  GlassCard(
                    softRim: true,
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: c.brandSoft,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: c.brandBorder),
                          ),
                          child: Icon(Icons.check, size: 18, color: c.brandInk),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tagihan bulan ini sudah dibayar semua',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: c.isGlass ? Colors.white : c.brandInk,
                                  shadows: c.isGlass ? c.softNeonShadows : null,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Daftar tagihan akan muncul kembali otomatis saat berganti bulan.',
                                style: TextStyle(fontSize: 12, color: c.inkSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...summary.unpaidItems.map((bill) => _unpaidCard(ctx, c, bill)),

                // 3. Tagihan Bulan Ini Sudah Dibayar (dengan histori tanggal & nominal)
                if (summary.paidItems.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Sudah dibayar · $monthLabel',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.inkPrimary),
                      ),
                      Text(
                        '${summary.paidCount} item',
                        style: kTabular.copyWith(fontSize: 12, color: c.brandInk),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...summary.paidItems.map((entry) => _paidCard(ctx, c, entry.bill, entry.payment)),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _metricTile(AppColors c, String label, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.bgSubtle,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: c.inkSecondary)),
          const SizedBox(height: 4),
          Text(
            value,
            style: kTabular.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: c.isGlass ? Colors.white : valueColor,
              shadows: c.isGlass ? c.softNeonShadows : null,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _unpaidCard(BuildContext context, AppColors c, MonthlyBillItem bill) {
    final est = bill.effectiveEstimate;
    final subParts = <String>[
      est > 0 ? 'Estimasi ${store.displayMoney(est)}' : 'Nominal fleksibel',
      if (bill.dueDay != null) 'Tgl ${bill.dueDay}',
      'Belum dibayar',
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        radius: 14,
        padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
        softRim: true,
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: c.bgSubtle,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.border),
              ),
              child: Icon(monthlyBillIconData(bill.iconKey), size: 18, color: c.inkSecondary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bill.name,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.isGlass ? Colors.white : c.inkPrimary,
                      shadows: c.isGlass ? c.softNeonShadows : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subParts.join(' · '),
                    style: kTabular.copyWith(fontSize: 11, color: c.inkSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            JellyTap(
              onTap: () => _openPaySheet(context, bill),
              child: Container(
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: c.isGlass ? Colors.transparent : c.brand,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: c.isGlass ? const Color(0xB8FFFFFF) : c.brand),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Bayar',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    shadows: c.isGlass ? c.activeNeonShadows : null,
                  ),
                ),
              ),
            ),
            _itemMenu(context, c, bill),
          ],
        ),
      ),
    );
  }

  Widget _paidCard(BuildContext context, AppColors c, MonthlyBillItem bill, MonthlyBillPayment payment) {
    final walletName = store.getWalletMeta(payment.wallet).shortName;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        radius: 14,
        padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
        softRim: false,
        subtle: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: c.brandSoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: c.brandBorder),
                  ),
                  child: Icon(Icons.check, size: 18, color: c.brandInk),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bill.name,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.inkPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tagihan bulan ini sudah dibayar',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.brandInk),
                      ),
                    ],
                  ),
                ),
                Text(
                  store.displayMoney(payment.amount),
                  style: kTabular.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: c.inkPrimary),
                ),
                _itemMenu(context, c, bill),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${formatMediumDate(payment.date)} · $walletName',
                  style: kTabular.copyWith(fontSize: 11, color: c.inkSecondary),
                ),
                Row(
                  children: [
                    if (bill.payments.isNotEmpty)
                      TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 30),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => _openHistorySheet(context, bill),
                        child: Text('Riwayat (${bill.payments.length})', style: const TextStyle(fontSize: 11)),
                      ),
                    TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 30),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () async {
                        final ok = await showConfirmDialog(
                          context,
                          title: 'Batalkan pembayaran bulan ini?',
                          message: 'Pembayaran "${bill.name}" (${formatRupiah(payment.amount)}) dibatalkan dan saldo dikembalikan ke $walletName.',
                          confirmLabel: 'Batalkan',
                        );
                        if (ok) {
                          store.undoMonthlyBillPaymentThisMonth(bill.id);
                          if (context.mounted) showAppSnack(context, 'Pembayaran "${bill.name}" dibatalkan.');
                        }
                      },
                      child: Text('Batal', style: TextStyle(fontSize: 11, color: c.dangerInk)),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemMenu(BuildContext context, AppColors c, MonthlyBillItem bill) {
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      icon: Icon(Icons.more_vert, size: 18, color: c.inkSecondary),
      onSelected: (action) async {
        if (action == 'edit') {
          await _openFormSheet(context, existing: bill);
        } else if (action == 'history') {
          await _openHistorySheet(context, bill);
        } else if (action == 'delete') {
          final ok = await showConfirmDialog(
            context,
            title: 'Hapus "${bill.name}"?',
            message: 'Daftar tagihan bulanan ini akan dihapus. Riwayat transaksi sebelumnya tetap tersimpan.',
            confirmLabel: 'Hapus',
          );
          if (ok) {
            store.deleteMonthlyBill(bill.id);
            if (context.mounted) showAppSnack(context, 'Tagihan "${bill.name}" dihapus.');
          }
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'edit', child: Text('Edit tagihan')),
        if (bill.payments.isNotEmpty) PopupMenuItem(value: 'history', child: Text('Riwayat (${bill.payments.length})')),
        const PopupMenuItem(value: 'delete', child: Text('Hapus')),
      ],
    );
  }

  Future<void> _openFormSheet(BuildContext context, {MonthlyBillItem? existing}) {
    return showAppBottomSheet(context, _MonthlyBillFormSheet(store: store, existing: existing));
  }

  Future<void> _openPaySheet(BuildContext context, MonthlyBillItem bill) {
    return showAppBottomSheet(context, _PayMonthlyBillSheet(store: store, bill: bill));
  }

  Future<void> _openHistorySheet(BuildContext context, MonthlyBillItem bill) {
    final ordered = [...bill.payments]..sort((a, b) => b.date.compareTo(a.date));
    return showAppBottomSheet(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(
            title: 'Riwayat ${bill.name}',
            subtitle: '${ordered.length} pembayaran tercatat',
            icon: monthlyBillIconData(bill.iconKey),
            iconBg: AppColors.of(context).brandSoft,
            iconBorder: AppColors.of(context).brandBorder,
            iconFg: AppColors.of(context).brandInk,
          ),
          Flexible(
            child: ordered.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Belum ada riwayat pembayaran untuk tagihan ini.',
                      style: TextStyle(fontSize: 12, color: AppColors.of(context).inkMuted),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(16),
                    itemCount: ordered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (ctx, i) {
                      final p = ordered[i];
                      final c = AppColors.of(ctx);
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: c.bgSubtle,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    monthKeyToLabel(p.monthKey),
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.inkPrimary),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${formatMediumDate(p.date)} · ${store.getWalletMeta(p.wallet).name}',
                                    style: kTabular.copyWith(fontSize: 11, color: c.inkSecondary),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              store.displayMoney(p.amount),
                              style: kTabular.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: c.brandInk),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyBillFormSheet extends StatefulWidget {
  final WalletStore store;
  final MonthlyBillItem? existing;
  const _MonthlyBillFormSheet({required this.store, this.existing});

  @override
  State<_MonthlyBillFormSheet> createState() => _MonthlyBillFormSheetState();
}

class _MonthlyBillFormSheetState extends State<_MonthlyBillFormSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _dueDayCtrl;
  late final TextEditingController _notesCtrl;
  late String _iconKey;
  late String _wallet;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final ids = widget.store.orderedActiveWalletIds;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _amountCtrl = TextEditingController(
      text: e != null && e.defaultAmount > 0 ? formatRupiah(e.defaultAmount, includePrefix: false) : '',
    );
    _dueDayCtrl = TextEditingController(text: e?.dueDay?.toString() ?? '');
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    _iconKey = e?.iconKey ?? 'bill';
    _wallet = (e != null && ids.contains(e.wallet)) ? e.wallet : ids.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    _dueDayCtrl.dispose();
    _notesCtrl.dispose();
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
          title: widget.existing == null ? 'Tambah pengeluaran bulanan' : 'Edit pengeluaran bulanan',
          subtitle: 'Muncul otomatis setiap ganti bulan',
          icon: monthlyBillIconData(_iconKey),
          iconBg: c.brandSoft,
          iconBorder: c.brandBorder,
          iconFg: c.brandInk,
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nama tagihan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 6),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(hintText: 'Contoh: Listrik, WiFi, BPJS, Oli Motor'),
                ),
                const SizedBox(height: 12),
                Text('Jenis ikon', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: kMonthlyBillIcons.map((opt) {
                    return GlassChip(
                      label: opt.label,
                      icon: opt.icon,
                      selected: _iconKey == opt.key,
                      onTap: () => setState(() => _iconKey = opt.key),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                RupiahField(
                  controller: _amountCtrl,
                  label: 'Estimasi nominal bulanan (opsional, memotong Dana Siap Pakai)',
                  presets: const [50000, 100000, 150000, 200000],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tgl pengingat', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _dueDayCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(hintText: '1-31'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Dompet default', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            initialValue: _wallet,
                            isExpanded: true,
                            items: ids
                                .map((id) => DropdownMenuItem(
                                      value: id,
                                      child: Text(widget.store.getWalletMeta(id).shortName, style: const TextStyle(fontSize: 13)),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _wallet = v);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Catatan (opsional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 6),
                TextField(
                  controller: _notesCtrl,
                  decoration: const InputDecoration(hintText: 'Nomor pelanggan / keterangan'),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _submit,
                    child: Text(widget.existing == null ? 'Simpan ke daftar' : 'Simpan perubahan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    final parsedDue = int.tryParse(_dueDayCtrl.text.trim());
    final err = widget.store.saveMonthlyBill(
      id: widget.existing?.id,
      name: _nameCtrl.text,
      defaultAmount: parseRupiah(_amountCtrl.text),
      dueDay: parsedDue != null && parsedDue >= 1 && parsedDue <= 31 ? parsedDue : null,
      iconKey: _iconKey,
      wallet: _wallet,
      notes: _notesCtrl.text,
    );
    if (err != null) {
      showAppSnack(context, err, isError: true);
      return;
    }
    if (parsedDue != null && parsedDue >= 1 && parsedDue <= 31) {
      await HomeWidgetBridge.requestNotificationPermission();
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    showAppSnack(context, widget.existing == null ? 'Pengeluaran bulanan ditambahkan.' : 'Pengeluaran bulanan diperbarui.');
  }
}

class _PayMonthlyBillSheet extends StatefulWidget {
  final WalletStore store;
  final MonthlyBillItem bill;
  const _PayMonthlyBillSheet({required this.store, required this.bill});

  @override
  State<_PayMonthlyBillSheet> createState() => _PayMonthlyBillSheetState();
}

class _PayMonthlyBillSheetState extends State<_PayMonthlyBillSheet> {
  late final TextEditingController _amountCtrl;
  late String _wallet;
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    final ids = widget.store.orderedActiveWalletIds;
    final est = widget.bill.effectiveEstimate;
    _amountCtrl = TextEditingController(text: est > 0 ? formatRupiah(est, includePrefix: false) : '');
    _wallet = ids.contains(widget.bill.wallet) ? widget.bill.wallet : ids.first;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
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
          title: 'Bayar ${widget.bill.name}',
          subtitle: 'Potong saldo dompet & tandai lunas bulan ini',
          icon: monthlyBillIconData(widget.bill.iconKey),
          iconBg: c.brandSoft,
          iconBorder: c.brandBorder,
          iconFg: c.brandInk,
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RupiahField(
                  controller: _amountCtrl,
                  label: 'Nominal dibayar bulan ini (Rp)',
                  presets: const [25000, 50000, 100000, 200000],
                ),
                const SizedBox(height: 14),
                Text('Bayar dari dompet', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _wallet,
                  isExpanded: true,
                  items: ids
                      .map((id) => DropdownMenuItem(
                            value: id,
                            child: Text(
                              '${widget.store.getWalletMeta(id).name} (${formatRupiah(widget.store.walletBalance(id))})',
                              style: const TextStyle(fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _wallet = v);
                  },
                ),
                const SizedBox(height: 14),
                Text('Tanggal bayar', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) setState(() => _date = picked);
                  },
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: c.bgCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: c.borderStrong),
                    ),
                    alignment: Alignment.centerLeft,
                    child: Text(formatDateInputStr(_date), style: kTabular.copyWith(fontSize: 13, color: c.inkPrimary)),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _submit,
                    child: const Text('Konfirmasi sudah dibayar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    final amount = parseRupiah(_amountCtrl.text);
    if (_wallet == widget.store.savingsWalletId) {
      final sm = widget.store.getSavingsMetrics();
      if (amount > sm.safeToSpend) {
        final ok = await showConfirmDialog(
          context,
          title: 'Potong saldo tabungan?',
          message: 'Membayar "${widget.bill.name}" (${formatRupiah(amount)}) dari ${sm.savingsWalletName} memakai tabungan ${formatRupiah(amount - sm.safeToSpend)}.',
          confirmLabel: 'Potong & bayar',
        );
        if (!ok || !mounted) return;
      }
    }
    final err = widget.store.payMonthlyBill(
      billId: widget.bill.id,
      amount: amount,
      wallet: _wallet,
      date: _date,
    );
    if (!mounted) return;
    if (err != null) {
      showAppSnack(context, err, isError: true);
      return;
    }
    Navigator.of(context).pop();
    showAppSnack(context, '${widget.bill.name} ditandai lunas bulan ini (${formatRupiah(amount)}).');
  }
}
