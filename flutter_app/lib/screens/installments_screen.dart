import 'package:material_ui/material_ui.dart';
import '../data/wallet_catalog.dart';
import '../models/wallet_models.dart';
import '../services/widget_bridge.dart';
import '../state/wallet_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';
import '../widgets/glass_ui.dart';

class InstallmentsScreen extends StatefulWidget {
  final WalletStore store;
  const InstallmentsScreen({super.key, required this.store});

  @override
  State<InstallmentsScreen> createState() => _InstallmentsScreenState();
}

class _InstallmentsScreenState extends State<InstallmentsScreen> {
  String _filter = 'active'; // active | finished

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final s = widget.store;
    final sum = s.getInstallmentSummary();
    final categories = s.getInstallmentCategoryBreakdown();

    const order = {
      'overdue': 0,
      'today': 1,
      'soon': 2,
      'upcoming': 3,
      'not_started': 4,
      'paid': 5,
      'finished': 6,
    };

    final items = s.state.installments
        .map((it) => InstallmentWithStatus(it, s.getInstallmentStatus(it)))
        .where((x) => _filter == 'finished' ? x.status.isFinished : !x.status.isFinished)
        .toList()
      ..sort((a, b) {
        final cmp = (order[a.status.status] ?? 9).compareTo(order[b.status.status] ?? 9);
        return cmp != 0 ? cmp : a.status.dueDay.compareTo(b.status.dueDay);
      });

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        // Top Summary Card
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Daftar cicilan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.inkPrimary)),
              const SizedBox(height: 2),
              Text(
                'Tagihan ${monthKeyToLabel(getMonthKey())} · ${sum.paidCount}/${sum.billCount} dibayar',
                style: TextStyle(fontSize: 12, color: c.inkSecondary),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _statBox(c, 'Total bulan ini', s.displayMoney(sum.totalThisMonth), c.inkPrimary)),
                  const SizedBox(width: 8),
                  Expanded(child: _statBox(c, 'Sudah bayar bulan ini', s.displayMoney(sum.paidAmount), c.brandInk)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _statBox(
                      c,
                      'Sisa cicilan tersisa',
                      s.displayMoney(sum.unpaidAmount),
                      sum.unpaidAmount > 0 ? c.dangerInk : c.brandInk,
                      sub: sum.unpaidCount > 0
                          ? '${sum.unpaidCount} cicilan belum lunas'
                          : (sum.billCount > 0 ? 'Semua lunas bulan ini' : 'Belum ada tagihan'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: _statBox(c, 'Sisa utang total', s.displayMoney(sum.totalRemainingDebt), c.inkPrimary)),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Rasio pemasukan', style: TextStyle(fontSize: 11, color: c.inkSecondary)),
                        Text(
                          sum.ratioPct == null
                              ? 'Belum ada pemasukan gaji'
                              : sum.ratioPct! > 50
                                  ? 'Tinggi (>50%)'
                                  : sum.ratioPct! > 30
                                      ? 'Waspada (>30%)'
                                      : 'Sehat (<=30%)',
                          style: TextStyle(
                            fontSize: 12,
                            color: sum.ratioPct == null
                                ? c.inkMuted
                                : sum.ratioPct! > 50
                                    ? c.dangerInk
                                    : sum.ratioPct! > 30
                                        ? c.amberInk
                                        : c.brandInk,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      sum.ratioPct == null ? '-' : '${sum.ratioPct}%',
                      style: kTabular.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: sum.ratioPct == null
                            ? c.inkPrimary
                            : sum.ratioPct! > 50
                                ? c.dangerInk
                                : sum.ratioPct! > 30
                                    ? c.amberInk
                                    : c.brandInk,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _openFormSheet(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah cicilan baru'),
                ),
              ),
            ],
          ),
        ),

        // Per-Category Summary Card
        if (categories.isNotEmpty) ...[
          const SizedBox(height: 12),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Ringkasan per kategori', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                    Text('Total tetap terjaga', style: TextStyle(fontSize: 11, color: c.inkSecondary)),
                  ],
                ),
                const SizedBox(height: 12),
                ...categories.map((cat) => _categoryCard(context, c, s, cat)),
              ],
            ),
          ),
        ],

        // Installment Items List
        const SizedBox(height: 12),
        GlassCard(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    _filterBtn(c, 'Aktif (${sum.activeCount})', _filter == 'active', () => setState(() => _filter = 'active')),
                    _filterBtn(c, 'Lunas (${sum.finishedCount})', _filter == 'finished', () => setState(() => _filter = 'finished')),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    _filter == 'finished' ? 'Belum ada cicilan yang lunas.' : 'Belum ada cicilan aktif.',
                    style: TextStyle(fontSize: 12, color: c.inkMuted),
                  ),
                )
              else
                ...items.map((entry) => _itemCard(context, c, s, entry)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _categoryCard(BuildContext context, AppColors c, WalletStore s, InstallmentCategorySummary cat) {
    final pct = cat.totalThisMonth > 0 ? (cat.paidThisMonth / cat.totalThisMonth).clamp(0.0, 1.0) : 0.0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: c.amberSoft, borderRadius: BorderRadius.circular(8), border: Border.all(color: c.amberBorder)),
                child: Icon(cat.meta.icon, size: 16, color: c.amberInk),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cat.meta.label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                    Text('${cat.paidCount}/${cat.billCount} dibayar bulan ini', style: TextStyle(fontSize: 11, color: c.inkSecondary)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Total cicilan', style: TextStyle(fontSize: 11, color: c.inkSecondary)),
                  Text(s.displayMoney(cat.totalThisMonth), style: kTabular.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(color: c.bgCard, borderRadius: BorderRadius.circular(8)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sudah bayar bln ini', style: TextStyle(fontSize: 11, color: c.inkSecondary)),
                      Text(s.displayMoney(cat.paidThisMonth), style: kTabular.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: c.brandInk)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(color: c.bgCard, borderRadius: BorderRadius.circular(8)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Belum lunas bln ini', style: TextStyle(fontSize: 11, color: c.inkSecondary)),
                      Text(
                        s.displayMoney(cat.unpaidThisMonth),
                        style: kTabular.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: cat.unpaidThisMonth > 0 ? c.dangerInk : c.brandInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: pct, minHeight: 5, backgroundColor: c.bgCard, color: c.brand),
          ),
          if (cat.unpaidCount > 0) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sisa cicilan tersisa (${cat.unpaidCount} belum lunas)',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.dangerInk),
                ),
                Text(s.displayMoney(cat.unpaidThisMonth), style: kTabular.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: c.dangerInk)),
              ],
            ),
          ],
          if (cat.totalRemainingDebt > 0) ...[
            const SizedBox(height: 4),
            Text(
              'Total belum lunas keseluruhan: ${s.displayMoney(cat.totalRemainingDebt)} (${cat.totalRemainingCount}x lagi)',
              style: kTabular.copyWith(fontSize: 11, color: c.inkSecondary),
            ),
          ],
          const SizedBox(height: 10),
          if (cat.unpaidItems.isNotEmpty)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 38)),
                onPressed: () => _handlePayCategory(context, cat),
                icon: const Icon(Icons.check, size: 16),
                label: Text('Sudah bayar bulan ini (${s.displayMoney(cat.unpaidThisMonth)})'),
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(color: c.brandSoft, borderRadius: BorderRadius.circular(10), border: Border.all(color: c.brandBorder)),
              alignment: Alignment.center,
              child: Text('Sudah bayar bulan ini', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.brandInk)),
            ),
        ],
      ),
    );
  }

  Future<void> _handlePayCategory(BuildContext context, InstallmentCategorySummary cat) async {
    final s = widget.store;
    final breach = s.savingsBreachForCategory(cat.meta.id);
    if (breach != null) {
      final sm = s.getSavingsMetrics();
      final ok = await showConfirmDialog(
        context,
        title: 'Potong tabungan (${cat.meta.label})?',
        message: 'Pembayaran kategori ${cat.meta.label} melebihi batas aman ${sm.savingsWalletName}. Tabungan akan terpakai ${formatRupiah(breach)}.',
        confirmLabel: 'Potong & bayar',
      );
      if (!ok) return;
    }
    final res = s.payInstallmentCategoryThisMonth(cat.meta.id);
    if (!context.mounted) return;
    if (res.error != null) {
      showAppSnack(context, res.error!, isError: true);
    } else {
      showAppSnack(context, 'Kategori ${cat.meta.label} (${res.paidCount} cicilan) dibayar. Total ${formatRupiah(res.totalDeducted)} terpotong.');
    }
  }

  Widget _itemCard(BuildContext context, AppColors c, WalletStore s, InstallmentWithStatus entry) {
    final it = entry.item;
    final st = entry.status;
    final type = getInstallmentType(it.type);
    final wm = s.getWalletMeta(it.wallet);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: c.amberSoft, borderRadius: BorderRadius.circular(10), border: Border.all(color: c.amberBorder)),
                child: Icon(type.icon, size: 18, color: c.amberInk),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(it.name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                    Text('${type.label} · Tgl ${it.dueDay} tiap bulan', style: TextStyle(fontSize: 11, color: c.inkSecondary)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _statusPill(c, it, st),
                        TonePill(text: wm.shortName, bg: c.bgCard, border: c.border, fg: c.inkSecondary),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(s.displayMoney(it.monthlyAmount), style: kTabular.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                  Text('/ bulan', style: TextStyle(fontSize: 11, color: c.inkSecondary)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (st.isOpenEnded)
            Text(
              'Rutin tanpa tenor · sudah bayar ${st.paidCount}x${st.billThisMonth ? ' · Sisa cicilan tersisa: ${s.displayMoney(it.monthlyAmount)}' : ''}',
              style: TextStyle(fontSize: 12, color: st.billThisMonth ? c.dangerInk : c.inkSecondary),
            )
          else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Progres: ${st.paidCount}/${st.tenor}x (total ${s.displayMoney(it.monthlyAmount * st.tenor)})',
                    style: kTabular.copyWith(fontSize: 11, color: c.inkSecondary)),
                Text(
                  st.isFinished ? 'Lunas' : 'Sisa ${st.remainingCount}x · ${s.displayMoney(st.remainingDebt ?? 0)}',
                  style: kTabular.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: st.isFinished ? c.brandInk : c.inkPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: st.progressPct / 100, minHeight: 6, backgroundColor: c.bgCard, color: c.brand),
            ),
            if (st.payoffKey != null) ...[
              const SizedBox(height: 4),
              Text('Perkiraan lunas: ${monthKeyToLabel(st.payoffKey)}', style: TextStyle(fontSize: 11, color: c.inkSecondary)),
            ],
          ],
          if (it.notes.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(it.notes, style: TextStyle(fontSize: 11, color: c.inkSecondary)),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              if (st.billThisMonth) ...[
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 38)),
                    onPressed: () => _handleQuickPayItem(context, it),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Sudah bayar bulan ini'),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.outlined(
                  tooltip: 'Atur dompet atau nominal',
                  onPressed: () => _openCustomPaySheet(context, it),
                  icon: const Icon(Icons.tune, size: 18),
                ),
              ] else if (st.paidThisMonth != null) ...[
                Expanded(
                  child: Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(color: c.brandSoft, borderRadius: BorderRadius.circular(10), border: Border.all(color: c.brandBorder)),
                    alignment: Alignment.center,
                    child: Text(
                      'Sudah bayar · ${formatShortDate(st.paidThisMonth!.date)} · ${s.getWalletMeta(st.paidThisMonth!.wallet).shortName}',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.brandInk),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 38), padding: const EdgeInsets.symmetric(horizontal: 10)),
                  onPressed: () async {
                    final ok = await showConfirmDialog(
                      context,
                      title: 'Batalkan pembayaran bulan ini?',
                      message: 'Pembayaran "${it.name}" akan dibatalkan dan saldo dikembalikan ke dompet.',
                      confirmLabel: 'Batalkan',
                    );
                    if (ok) {
                      s.undoInstallmentPaymentThisMonth(it.id);
                      if (context.mounted) showAppSnack(context, 'Pembayaran "${it.name}" dibatalkan.');
                    }
                  },
                  child: const Text('Batal', style: TextStyle(fontSize: 12)),
                ),
              ],
              IconButton(
                tooltip: 'Edit cicilan',
                onPressed: () => _openFormSheet(context, existing: it),
                icon: Icon(Icons.edit_outlined, size: 18, color: c.inkSecondary),
              ),
              IconButton(
                tooltip: 'Hapus cicilan',
                onPressed: () async {
                  final ok = await showConfirmDialog(
                    context,
                    title: 'Hapus cicilan "${it.name}"?',
                    message: 'Daftar cicilan ini akan dihapus. Riwayat pembayaran di transaksi tetap tersimpan.',
                    confirmLabel: 'Hapus',
                  );
                  if (ok) {
                    s.deleteInstallment(it.id);
                    if (context.mounted) showAppSnack(context, 'Cicilan "${it.name}" dihapus.');
                  }
                },
                icon: Icon(Icons.delete_outline, size: 18, color: c.dangerInk),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleQuickPayItem(BuildContext context, InstallmentItem it) async {
    final s = widget.store;
    if (it.wallet == s.savingsWalletId) {
      final sm = s.getSavingsMetrics();
      if (it.monthlyAmount > sm.safeToSpend) {
        final ok = await showConfirmDialog(
          context,
          title: 'Potong saldo tabungan?',
          message: 'Membayar "${it.name}" (${formatRupiah(it.monthlyAmount)}) dari ${sm.savingsWalletName} memakai tabungan ${formatRupiah(it.monthlyAmount - sm.safeToSpend)}.',
          confirmLabel: 'Potong & bayar',
        );
        if (!ok) return;
      }
    }
    final err = s.payInstallment(installmentId: it.id);
    if (!context.mounted) return;
    if (err != null) {
      showAppSnack(context, err, isError: true);
    } else {
      showAppSnack(context, 'Sudah bayar bulan ini: "${it.name}". Saldo ${s.getWalletMeta(it.wallet).name} terpotong ${formatRupiah(it.monthlyAmount)}.');
    }
  }

  Widget _statusPill(AppColors c, InstallmentItem it, InstallmentStatus st) {
    switch (st.status) {
      case 'finished':
        return TonePill(text: 'Lunas', bg: c.brandSoft, border: c.brandBorder, fg: c.brandInk);
      case 'paid':
        return TonePill(text: 'Dibayar bulan ini', bg: c.brandSoft, border: c.brandBorder, fg: c.brandInk);
      case 'not_started':
        return TonePill(text: 'Mulai ${monthKeyToLabel(it.startMonth, short: true)}', bg: c.tealSoft, border: c.tealBorder, fg: c.tealInk);
      case 'overdue':
        return TonePill(text: 'Telat ${st.daysToDue.abs()} hari', bg: c.dangerSoft, border: c.dangerBorder, fg: c.dangerInk);
      case 'today':
        return TonePill(text: 'Jatuh tempo hari ini', bg: c.dangerSoft, border: c.dangerBorder, fg: c.dangerInk);
      case 'soon':
        return TonePill(text: 'H-${st.daysToDue}', bg: c.amberSoft, border: c.amberBorder, fg: c.amberInk);
      default:
        return TonePill(text: '${st.daysToDue} hari lagi', bg: c.bgCard, border: c.border, fg: c.inkSecondary);
    }
  }

  Widget _statBox(AppColors c, String label, String val, Color color, {String? sub}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: c.inkSecondary)),
          const SizedBox(height: 2),
          Text(val, style: kTabular.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
          if (sub != null) ...[
            const SizedBox(height: 2),
            Text(sub, style: TextStyle(fontSize: 11, color: c.inkMuted)),
          ],
        ],
      ),
    );
  }

  Widget _filterBtn(AppColors c, String text, bool active, VoidCallback onTap) {
    return Expanded(
      child: JellyTap(
        onTap: onTap,
        child: c.isGlass
            ? CustomPaint(
                foregroundPainter: LiquidGlassRimPainter(
                  radius: 9,
                  lit: active,
                ),
                child: Container(
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      color: active ? Colors.white : c.inkInactive,
                      shadows: active ? c.activeNeonShadows : null,
                    ),
                  ),
                ),
              )
            : AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? c.brand : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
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

  Future<void> _openFormSheet(BuildContext context, {InstallmentItem? existing}) {
    return showAppBottomSheet(context, _InstallmentFormSheet(store: widget.store, existing: existing));
  }

  Future<void> _openCustomPaySheet(BuildContext context, InstallmentItem item) {
    return showAppBottomSheet(context, _InstallmentPaySheet(store: widget.store, item: item));
  }
}

class _InstallmentFormSheet extends StatefulWidget {
  final WalletStore store;
  final InstallmentItem? existing;
  const _InstallmentFormSheet({required this.store, this.existing});

  @override
  State<_InstallmentFormSheet> createState() => _InstallmentFormSheetState();
}

class _InstallmentFormSheetState extends State<_InstallmentFormSheet> {
  late TextEditingController _nameCtrl;
  late TextEditingController _amountCtrl;
  late TextEditingController _tenorCtrl;
  late TextEditingController _paidCtrl;
  late TextEditingController _dueDayCtrl;
  late TextEditingController _startMonthCtrl;
  late TextEditingController _noteCtrl;
  late String _type;
  late String _wallet;
  bool _markPaidNow = false;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    final ids = widget.store.orderedActiveWalletIds;
    _nameCtrl = TextEditingController(text: ex?.name ?? '');
    _amountCtrl = TextEditingController(text: ex != null ? formatRupiah(ex.monthlyAmount, includePrefix: false) : '');
    _tenorCtrl = TextEditingController(text: ex != null && ex.tenor > 0 ? '${ex.tenor}' : '');
    _paidCtrl = TextEditingController(text: '${ex?.initialPaid ?? 0}');
    _dueDayCtrl = TextEditingController(text: '${ex?.dueDay ?? DateTime.now().day}');
    _startMonthCtrl = TextEditingController(text: ex?.startMonth ?? getMonthKey());
    _noteCtrl = TextEditingController(text: ex?.notes ?? '');
    _type = ex?.type ?? 'paylater';
    _wallet = (ex != null && ids.contains(ex.wallet)) ? ex.wallet : ids.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    _tenorCtrl.dispose();
    _paidCtrl.dispose();
    _dueDayCtrl.dispose();
    _startMonthCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final ids = widget.store.orderedActiveWalletIds;
    final isEdit = widget.existing != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetHeader(
          title: isEdit ? 'Edit cicilan' : 'Tambah cicilan baru',
          subtitle: 'Paylater, HP, kendaraan, pinjaman, atau rutin',
          icon: Icons.credit_card_outlined,
          iconBg: c.amberSoft,
          iconBorder: c.amberBorder,
          iconFg: c.amberInk,
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('1. Nama cicilan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 6),
                TextField(controller: _nameCtrl, decoration: const InputDecoration(hintText: 'Paylater HP, Kredit Motor')),
                const SizedBox(height: 14),
                Text('2. Jenis cicilan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: kInstallmentTypes.map((t) {
                    final sel = _type == t.id;
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() => _type = t.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: sel ? c.brandSoft : c.bgSubtle,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: sel ? c.brand : c.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(t.icon, size: 15, color: sel ? c.brandInk : c.inkSecondary),
                            const SizedBox(width: 6),
                            Text(t.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: sel ? c.brandInk : c.inkPrimary)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                RupiahField(controller: _amountCtrl, label: '3. Nominal per bulan (Rp)'),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('4. Tenor (x bulan)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                          const SizedBox(height: 6),
                          TextField(controller: _tenorCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Kosong = rutin')),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('5. Sudah dibayar', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                          const SizedBox(height: 6),
                          TextField(controller: _paidCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: '0')),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('6. Jatuh tempo tgl', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                          const SizedBox(height: 6),
                          TextField(controller: _dueDayCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: '1-31')),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('7. Mulai bulan (YYYY-MM)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                          const SizedBox(height: 6),
                          TextField(controller: _startMonthCtrl, decoration: const InputDecoration(hintText: '2026-12')),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text('8. Dompet / metode pembayaran', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _wallet,
                  items: ids
                      .map((id) => DropdownMenuItem(
                            value: id,
                            child: Text('${widget.store.getWalletMeta(id).name} (${formatRupiah(widget.store.walletBalance(id))})',
                                style: const TextStyle(fontSize: 13)),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _wallet = v);
                  },
                ),
                if (!isEdit) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(12)),
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _markPaidNow,
                      onChanged: (v) => setState(() => _markPaidNow = v == true),
                      title: Text('Sudah bayar bulan ini', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                      subtitle: Text('Otomatis memotong saldo dompet di atas sesuai nominal cicilan', style: TextStyle(fontSize: 11, color: c.inkSecondary)),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Text('9. Catatan (opsional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 6),
                TextField(controller: _noteCtrl, decoration: const InputDecoration(hintText: 'Shopee PayLater, cicilan HP')),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final err = widget.store.saveInstallment(
                        editId: widget.existing?.id,
                        name: _nameCtrl.text,
                        type: _type,
                        monthlyAmount: parseRupiah(_amountCtrl.text),
                        tenor: int.tryParse(_tenorCtrl.text.trim()) ?? 0,
                        initialPaid: int.tryParse(_paidCtrl.text.trim()) ?? 0,
                        dueDay: int.tryParse(_dueDayCtrl.text.trim()) ?? 1,
                        startMonth: _startMonthCtrl.text.trim().isEmpty ? getMonthKey() : _startMonthCtrl.text.trim(),
                        wallet: _wallet,
                        notes: _noteCtrl.text,
                        markPaidNow: _markPaidNow,
                      );
                      if (err != null) {
                        showAppSnack(context, err, isError: true);
                        return;
                      }
                      HomeWidgetBridge.requestNotificationPermission();
                      Navigator.of(context).pop();
                      showAppSnack(context, isEdit ? 'Cicilan diperbarui.' : (_markPaidNow ? 'Cicilan ditambahkan & saldo terpotong.' : 'Cicilan ditambahkan.'));
                    },
                    child: const Text('Simpan cicilan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InstallmentPaySheet extends StatefulWidget {
  final WalletStore store;
  final InstallmentItem item;
  const _InstallmentPaySheet({required this.store, required this.item});

  @override
  State<_InstallmentPaySheet> createState() => _InstallmentPaySheetState();
}

class _InstallmentPaySheetState extends State<_InstallmentPaySheet> {
  late TextEditingController _amountCtrl;
  late String _wallet;
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    _amountCtrl = TextEditingController(text: formatRupiah(widget.item.monthlyAmount, includePrefix: false));
    final ids = widget.store.orderedActiveWalletIds;
    _wallet = ids.contains(widget.item.wallet) ? widget.item.wallet : ids.first;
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
          title: 'Bayar ${widget.item.name}',
          subtitle: 'Atur nominal, dompet, atau tanggal bayar',
          icon: Icons.payments_outlined,
          iconBg: c.amberSoft,
          iconBorder: c.amberBorder,
          iconFg: c.amberInk,
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RupiahField(controller: _amountCtrl, label: 'Nominal dibayar (Rp)'),
              const SizedBox(height: 14),
              Text('Bayar dari dompet', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _wallet,
                items: ids
                    .map((id) => DropdownMenuItem(
                          value: id,
                          child: Text('${widget.store.getWalletMeta(id).name} (${formatRupiah(widget.store.walletBalance(id))})',
                              style: const TextStyle(fontSize: 13)),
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
                  final p = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2020), lastDate: DateTime(2035));
                  if (p != null) setState(() => _date = p);
                },
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: c.bgCard, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.borderStrong)),
                  alignment: Alignment.centerLeft,
                  child: Text(formatDateInputStr(_date), style: kTabular.copyWith(fontSize: 13, color: c.inkPrimary)),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final err = widget.store.payInstallment(
                      installmentId: widget.item.id,
                      customAmount: parseRupiah(_amountCtrl.text),
                      customWallet: _wallet,
                      date: _date,
                    );
                    if (err != null) {
                      showAppSnack(context, err, isError: true);
                      return;
                    }
                    Navigator.of(context).pop();
                    showAppSnack(context, 'Cicilan "${widget.item.name}" dibayar dari ${widget.store.getWalletMeta(_wallet).name}.');
                  },
                  child: const Text('Konfirmasi bayar cicilan'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
