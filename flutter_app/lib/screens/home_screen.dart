import 'package:material_ui/material_ui.dart';
import '../data/wallet_catalog.dart';
import '../models/wallet_models.dart';
import '../state/wallet_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';
import '../widgets/glass_ui.dart';
import '../widgets/transaction_sheets.dart';
import '../widgets/wallet_savings_sheets.dart';
import 'monthly_bills_screen.dart';
import 'wallet_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final WalletStore store;
  final VoidCallback onOpenInstallments;
  final VoidCallback onOpenAiChat;

  const HomeScreen({
    super.key,
    required this.store,
    required this.onOpenInstallments,
    required this.onOpenAiChat,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _otherWalletsExpanded = false;
  String _txQuickFilter = 'all'; // all | current_month | income | expense | topup | transfer
  DateTime? _selectedDate;
  bool _txExpanded = false;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final s = widget.store;
    final totalAll = s.getTotalAllBalance();
    final totalSafe = s.getTotalSafeSpendable();
    final sm = s.getSavingsMetrics();
    final inst = s.getInstallmentSummary();
    final bills = s.getMonthlyBillsSummary();
    final reservedObligations = inst.unpaidAmount + bills.unpaidEstimateThisMonth;
    final health = s.evaluateFinancialHealth();
    final favs = s.state.favoriteWallets.where((id) => s.state.activeWallets.contains(id)).toList();
    final others = s.state.activeWallets.where((id) => !favs.contains(id)).toList();

    final filteredTx = _filterTransactions(s.state.transactions);
    final visibleTx = _txExpanded ? filteredTx : filteredTx.take(8).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        // Global savings alert if below target
        if (sm.isBelowTarget || sm.isAtLimit) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.dangerSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.dangerBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded, size: 18, color: c.dangerInk),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sm.isBelowTarget
                            ? 'Tabungan ${sm.savingsWalletName} terpakai'
                            : 'Batas aman ${sm.savingsWalletName} habis',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.dangerInk),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sm.isBelowTarget
                            ? 'Saldo ${s.displayMoney(sm.sbBalance)} di bawah komitmen ${s.displayMoney(sm.totalCommitted)} (terpakai ${s.displayMoney(sm.encroachedAmount)}).'
                            : 'Saldo pas di komitmen tabungan (${s.displayMoney(sm.totalCommitted)}). Gunakan dompet lain atau catat tabungan terpakai.',
                        style: TextStyle(fontSize: 12, color: c.dangerInk, height: 1.35),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Hero Net Worth Card (Botanical Emerald / Soft Gradient / Crystal Border-Only Liquid Glass)
        c.isGlass
            ? GlassCard(
                padding: const EdgeInsets.all(20),
                radius: 22,
                glowing: false,
                softRim: true,
                blurSigma: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total saldo aktif', style: TextStyle(color: c.inkSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
                        JellyTap(
                          onTap: s.toggleHideBalance,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              s.state.hideBalance ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              size: 18,
                              color: Colors.white,
                              shadows: c.activeNeonShadows,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.displayMoney(totalAll),
                      style: kTabular.copyWith(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        shadows: c.activeNeonShadows,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: CustomPaint(
                            foregroundPainter: const LiquidGlassRimPainter(radius: 12, lit: false, softRim: true),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Dana siap pakai', style: TextStyle(color: c.inkSecondary, fontSize: 11)),
                                  const SizedBox(height: 2),
                                  Text(
                                    s.displayMoney(totalSafe),
                                    style: kTabular.copyWith(
                                      color: totalSafe < 0 ? c.dangerInk : Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      shadows: totalSafe < 0 ? null : c.activeNeonShadows,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (reservedObligations > 0) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      'Tagihan: -${s.displayMoney(reservedObligations)}',
                                      style: kTabular.copyWith(color: c.inkSecondary, fontSize: 10),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: CustomPaint(
                            foregroundPainter: const LiquidGlassRimPainter(radius: 12, lit: false, softRim: true),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    sm.accumulated == 0 && sm.totalUsed > 0 ? 'Tabungan terpakai' : 'Tabungan terkunci',
                                    style: TextStyle(color: c.inkSecondary, fontSize: 11),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    s.displayMoney(sm.accumulated + (sm.isCurrentMonthFulfilled ? 0 : sm.currentMonthSaved)),
                                    style: kTabular.copyWith(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600, shadows: c.activeNeonShadows),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            : Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [c.heroStart, c.heroEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total saldo aktif', style: TextStyle(color: Color(0xFFD1FAE5), fontSize: 12, fontWeight: FontWeight.w500)),
                        JellyTap(
                          onTap: s.toggleHideBalance,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              s.state.hideBalance ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              size: 18,
                              color: const Color(0xFFD1FAE5),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.displayMoney(totalAll),
                      style: kTabular.copyWith(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Dana siap pakai', style: TextStyle(color: Color(0xFFD1FAE5), fontSize: 11)),
                                const SizedBox(height: 2),
                                Text(
                                  s.displayMoney(totalSafe),
                                  style: kTabular.copyWith(
                                    color: totalSafe < 0 ? const Color(0xFFFECDD3) : Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (reservedObligations > 0) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    'Tagihan: -${s.displayMoney(reservedObligations)}',
                                    style: kTabular.copyWith(color: const Color(0xFFD1FAE5), fontSize: 10),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sm.accumulated == 0 && sm.totalUsed > 0 ? 'Tabungan terpakai' : 'Tabungan terkunci',
                                  style: const TextStyle(color: Color(0xFFD1FAE5), fontSize: 11),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  s.displayMoney(sm.accumulated + (sm.isCurrentMonthFulfilled ? 0 : sm.currentMonthSaved)),
                                  style: kTabular.copyWith(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
        const SizedBox(height: 12),

        // Quick Actions (4 quiet buttons)
        Row(
          children: [
            _quickAction(c, Icons.arrow_upward, 'Keluar', c.dangerInk, () => showExpenseSheet(context, s)),
            const SizedBox(width: 8),
            _quickAction(c, Icons.arrow_downward, 'Masuk', c.brandInk, () => showIncomeSheet(context, s)),
            const SizedBox(width: 8),
            _quickAction(c, Icons.add_circle_outline, 'Tambah saldo', c.brandInk, () => showTopupSheet(context, s)),
            const SizedBox(width: 8),
            _quickAction(c, Icons.swap_horiz, 'Pindah', c.amberInk, () => showTransferSheet(context, s)),
          ],
        ),

        // Unpaid Monthly Installment Reminder Banner (auto-shows when bills due this month)
        if (inst.unpaidCount > 0) ...[
          const SizedBox(height: 12),
          _installmentReminderBanner(context, c, s, inst),
        ],
        const SizedBox(height: 16),

        // 4 Favorite Wallets Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Dompet favorit', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.inkPrimary)),
            TextButton(
              onPressed: () => showWalletManagerSheet(context, s),
              child: const Text('Kelola dompet', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: favs.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.75,
          ),
          itemBuilder: (ctx, i) {
            final wid = favs[i];
            final m = s.getWalletMeta(wid);
            final bal = s.walletBalance(wid);
            return JellyTap(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => WalletDetailScreen(store: s, walletId: wid)),
              ),
              child: GlassCard(
                padding: const EdgeInsets.all(12),
                radius: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        WalletBadge(meta: m, size: 28, radius: 8, fontSize: 9),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            m.shortName,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: c.isGlass ? Colors.white : c.inkPrimary,
                              shadows: c.isGlass ? c.softNeonShadows : null,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        JellyTap(
                          onTap: () => showTopupSheet(context, s, initialWallet: wid),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: c.isGlass ? Colors.transparent : c.brandSoft,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: c.brandBorder),
                            ),
                            child: Icon(Icons.add, size: 16, color: c.brandInk, shadows: c.isGlass ? c.activeNeonShadows : null),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.displayMoney(bal),
                          style: kTabular.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: c.isGlass ? Colors.white : c.inkPrimary,
                            shadows: c.isGlass ? c.softNeonShadows : null,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(m.badge, style: TextStyle(fontSize: 11, color: c.inkMuted)),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        // Other Wallets collapsible drawer
        if (others.isNotEmpty) ...[
          const SizedBox(height: 8),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _otherWalletsExpanded = !_otherWalletsExpanded),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: c.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Dompet lainnya (${others.length})', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                  Icon(_otherWalletsExpanded ? Icons.expand_less : Icons.expand_more, size: 18, color: c.inkSecondary),
                ],
              ),
            ),
          ),
          if (_otherWalletsExpanded) ...[
            const SizedBox(height: 8),
            ...others.map((wid) {
              final m = s.getWalletMeta(wid);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: c.bgCard, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.border)),
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => WalletDetailScreen(store: s, walletId: wid)),
                  ),
                  child: Row(
                    children: [
                      WalletBadge(meta: m, size: 32, radius: 8, fontSize: 9),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.name, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                            Text(s.displayMoney(s.walletBalance(wid)), style: kTabular.copyWith(fontSize: 12, color: c.inkSecondary)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.add_circle_outline, size: 20, color: c.brandInk),
                        onPressed: () => showTopupSheet(context, s, initialWallet: wid),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
        const SizedBox(height: 16),

        // Savings Protection Card
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Proteksi tabungan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                      Text('Dompet: ${sm.savingsWalletName}', style: TextStyle(fontSize: 11, color: c.inkSecondary)),
                    ],
                  ),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => showSavingsTargetSheet(context, s),
                        child: const Text('Target', style: TextStyle(fontSize: 12)),
                      ),
                      TextButton(
                        onPressed: () => showSavingsDetailSheet(context, s),
                        child: const Text('Detail', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _subBox(
                      c,
                      sm.accumulated == 0 && sm.totalUsed > 0 ? 'Tabungan terpakai' : 'Tabungan saat ini',
                      s.displayMoney(sm.accumulated),
                      c.brandInk,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _subBox(
                      c,
                      'Target ${sm.currentMonthName.split(' ').first}',
                      '${s.displayMoney(sm.currentMonthSaved)} / ${s.displayMoney(sm.monthlyTarget)}',
                      c.inkPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: sm.progressPct / 100,
                  minHeight: 6,
                  backgroundColor: c.bgSubtle,
                  color: c.brand,
                ),
              ),
              if (!sm.isCurrentMonthFulfilled && sm.isMonthTargetAchieved) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      final err = s.lockCurrentMonthSavings();
                      showAppSnack(context, err ?? 'Target tabungan ${sm.currentMonthName} berhasil dikunci.', isError: err != null);
                    },
                    child: Text('Kunci tabungan ${sm.currentMonthName}'),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Installments Summary Home Card
        JellyTap(
          onTap: widget.onOpenInstallments,
          child: GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Cicilan bulan ini', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                    Row(
                      children: [
                        Text('${inst.paidCount}/${inst.billCount} lunas', style: kTabular.copyWith(fontSize: 12, color: c.inkSecondary)),
                        const SizedBox(width: 4),
                        Icon(Icons.chevron_right, size: 18, color: c.inkSecondary),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _inlineMetric(c, 'Total', s.displayMoney(inst.totalThisMonth), c.inkPrimary)),
                    Expanded(
                      child: _inlineMetric(
                        c,
                        'Belum bayar',
                        s.displayMoney(inst.unpaidAmount),
                        inst.unpaidAmount > 0 ? c.dangerInk : c.brandInk,
                      ),
                    ),
                    Expanded(
                      child: _inlineMetric(
                        c,
                        'Siap pakai',
                        s.displayMoney(totalSafe),
                        totalSafe < 0 ? c.dangerInk : c.brandInk,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Compact Monthly Bills Checklist Entry Card (opens dedicated Tagihan Bulanan page)
        JellyTap(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => MonthlyBillsScreen(store: s)),
          ),
          child: GlassCard(
            softRim: true,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: bills.unpaidCount == 0 && bills.totalCount > 0 ? c.brandSoft : c.bgSubtle,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: bills.unpaidCount == 0 && bills.totalCount > 0 ? c.brandBorder : c.border,
                    ),
                  ),
                  child: Icon(
                    bills.unpaidCount == 0 && bills.totalCount > 0
                        ? Icons.check
                        : Icons.receipt_long_outlined,
                    size: 18,
                    color: bills.unpaidCount == 0 && bills.totalCount > 0 ? c.brandInk : c.inkSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Tagihan bulanan',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: c.isGlass ? Colors.white : c.inkPrimary,
                              shadows: c.isGlass ? c.softNeonShadows : null,
                            ),
                          ),
                          Text(
                            '${bills.paidCount}/${bills.totalCount} lunas',
                            style: kTabular.copyWith(
                              fontSize: 11,
                              color: bills.unpaidCount == 0 && bills.totalCount > 0 ? c.brandInk : c.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        bills.totalCount == 0
                            ? 'Atur ceklis listrik, air, BPJS, JHT, oli motor'
                            : bills.unpaidCount == 0
                                ? 'Tagihan bulan ini sudah dibayar (${s.displayMoney(bills.paidAmountThisMonth)})'
                                : 'Belum dibayar: ${bills.unpaidItems.take(3).map((b) => b.name).join(', ')}${bills.unpaidCount > 3 ? ' +${bills.unpaidCount - 3}' : ''}',
                        style: TextStyle(fontSize: 12, color: c.inkSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right, size: 18, color: c.inkSecondary),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // AI Assistant Smart Banner
        JellyTap(
          onTap: widget.onOpenAiChat,
          child: GlassCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: c.brandSoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: c.brandBorder),
                  ),
                  child: Icon(Icons.auto_awesome_outlined, size: 18, color: c.brandInk),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('Asisten Keuangan AI', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                          const SizedBox(width: 8),
                          TonePill(
                            text: s.geminiApiKey.isNotEmpty ? 'Gemini 3.8 Flash' : 'Offline',
                            bg: s.geminiApiKey.isNotEmpty ? c.brandSoft : c.bgSubtle,
                            border: s.geminiApiKey.isNotEmpty ? c.brandBorder : c.border,
                            fg: s.geminiApiKey.isNotEmpty ? c.brandInk : c.inkSecondary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        health.message,
                        style: TextStyle(fontSize: 12, color: c.inkSecondary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 18, color: c.inkSecondary),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Transaction History Section
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Riwayat transaksi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                      Text('${filteredTx.length} catatan', style: kTabular.copyWith(fontSize: 11, color: c.inkSecondary)),
                    ],
                  ),
                  GlassChip(
                    label: _selectedDate == null ? 'Pilih tanggal' : formatMediumDate(_selectedDate!.toIso8601String()),
                    icon: Icons.calendar_today_outlined,
                    selected: _selectedDate != null,
                    alwaysLit: true,
                    onTap: _pickFilterDate,
                    onClear: _selectedDate == null ? null : () => setState(() => _selectedDate = null),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _searchCtrl,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search, size: 18),
                  hintText: 'Cari catatan atau dompet',
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final chip in const [
                      ('all', 'Semua'),
                      ('current_month', 'Bulan ini'),
                      ('income', 'Masuk'),
                      ('expense', 'Keluar'),
                      ('topup', '+ Saldo'),
                      ('transfer', 'Pindah'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: GlassChip(
                          label: chip.$2,
                          selected: _txQuickFilter == chip.$1,
                          onTap: () => setState(() {
                            _txQuickFilter = chip.$1;
                            if (chip.$1 == 'current_month') _selectedDate = null;
                          }),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (visibleTx.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text('Belum ada transaksi sesuai filter.', style: TextStyle(fontSize: 12, color: c.inkMuted)),
                  ),
                )
              else
                ...visibleTx.map((tx) => _txRow(c, s, tx)),
              if (filteredTx.length > 8) ...[
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => setState(() => _txExpanded = !_txExpanded),
                    child: Text(_txExpanded ? 'Ringkas riwayat' : 'Lihat semua (${filteredTx.length})'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickFilterDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 2, 12, 31),
      helpText: 'Pilih tanggal transaksi',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
        if (_txQuickFilter == 'current_month') _txQuickFilter = 'all';
      });
    }
  }

  List<WalletTransaction> _filterTransactions(List<WalletTransaction> list) {
    final now = DateTime.now();
    final q = _searchCtrl.text.trim().toLowerCase();
    return list.where((tx) {
      final d = DateTime.tryParse(tx.date)?.toLocal();
      if (_selectedDate != null) {
        if (d == null ||
            d.year != _selectedDate!.year ||
            d.month != _selectedDate!.month ||
            d.day != _selectedDate!.day) {
          return false;
        }
      }
      if (_txQuickFilter == 'current_month') {
        if (d == null || d.month != now.month || d.year != now.year) return false;
      } else if (_txQuickFilter == 'income') {
        if (tx.type != 'income' && tx.type != 'topup') return false;
      } else if (_txQuickFilter != 'all' && tx.type != _txQuickFilter) {
        return false;
      }
      if (q.isNotEmpty) {
        final wName = tx.type == 'transfer'
            ? '${widget.store.getWalletMeta(tx.fromWallet).name} ${widget.store.getWalletMeta(tx.toWallet).name}'
            : widget.store.getWalletMeta(tx.wallet).name;
        final subLabel = getIncomeSubTypeLabel(tx.incomeSubType);
        final catLabel = tx.type == 'expense' ? getExpenseCategory(tx.category).label : '';
        final hay = '${tx.note} $wName $subLabel $catLabel'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  Widget _txRow(AppColors c, WalletStore s, WalletTransaction tx) {
    final dateStr = formatShortDate(tx.date);
    late Widget leading;
    late String title;
    late String sub;
    late String amountStr;
    late Color amountColor;

    if (tx.type == 'expense') {
      final cat = getExpenseCategory(tx.category);
      final wm = s.getWalletMeta(tx.wallet);
      leading = WalletBadge(meta: wm, size: 36, radius: 9, fontSize: 10);
      title = tx.note.isEmpty ? cat.label : tx.note;
      sub = '${wm.shortName} · ${cat.label} · $dateStr';
      amountStr = '-${s.displayMoney(tx.amount)}';
      amountColor = c.dangerInk;
    } else if (tx.type == 'income' || tx.type == 'topup') {
      final wm = s.getWalletMeta(tx.wallet);
      final subLabel = getIncomeSubTypeLabel(tx.incomeSubType);
      leading = WalletBadge(meta: wm, size: 36, radius: 9, fontSize: 10);
      title = tx.note.isEmpty ? (tx.type == 'topup' ? 'Tambah Saldo' : 'Pemasukan') : tx.note;
      sub = tx.type == 'topup'
          ? '${wm.shortName} · Tambah Saldo${subLabel.isEmpty ? '' : ' · $subLabel'} · $dateStr'
          : '${wm.shortName} · ${subLabel.isEmpty ? 'Pasif' : subLabel} · $dateStr';
      amountStr = '+${s.displayMoney(tx.amount)}';
      amountColor = c.brandInk;
    } else {
      final fm = s.getWalletMeta(tx.fromWallet);
      final tm = s.getWalletMeta(tx.toWallet);
      leading = Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: c.amberSoft, borderRadius: BorderRadius.circular(9), border: Border.all(color: c.amberBorder)),
        child: Icon(Icons.swap_horiz, size: 18, color: c.amberInk),
      );
      title = tx.note.isEmpty ? 'Pindah Dana' : tx.note;
      sub = '${fm.shortName} ke ${tm.shortName} · $dateStr';
      amountStr = s.displayMoney(tx.amount);
      amountColor = c.amberInk;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.inkPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(sub, style: TextStyle(fontSize: 11, color: c.inkSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(amountStr, style: kTabular.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: amountColor)),
          PopupMenuButton<String>(
            padding: EdgeInsets.zero,
            icon: Icon(Icons.more_vert, size: 18, color: c.inkSecondary),
            onSelected: (action) async {
              if (action == 'edit') {
                await showEditTransactionSheet(context, s, tx);
              } else if (action == 'delete') {
                final ok = await showConfirmDialog(
                  context,
                  title: 'Hapus transaksi?',
                  message: 'Saldo dompet terkait akan otomatis disesuaikan kembali.',
                  confirmLabel: 'Hapus',
                );
                if (ok) {
                  s.deleteTransaction(tx.id);
                  if (mounted) showAppSnack(context, 'Transaksi dihapus dan saldo disesuaikan.');
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Hapus')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _installmentReminderBanner(BuildContext context, AppColors c, WalletStore s, InstallmentSummary inst) {
    final nd = inst.nextDue;
    final isUrgent = inst.overdueCount > 0 || (nd != null && nd.status.daysToDue <= 3);
    final accentColor = isUrgent ? (inst.overdueCount > 0 ? c.dangerInk : c.amberInk) : c.brandInk;
    final dueText = nd == null
        ? '${inst.unpaidCount} cicilan belum dibayar bulan ini'
        : nd.status.daysToDue < 0
            ? '${nd.item.name} telat ${nd.status.daysToDue.abs()} hari (tgl ${nd.status.dueDay})'
            : nd.status.daysToDue == 0
                ? '${nd.item.name} jatuh tempo hari ini (tgl ${nd.status.dueDay})'
                : '${nd.item.name} jatuh tempo tgl ${nd.status.dueDay} (H-${nd.status.daysToDue})';

    return JellyTap(
      onTap: widget.onOpenInstallments,
      child: c.isGlass
          ? GlassCard(
              radius: 14,
              padding: const EdgeInsets.all(12),
              softRim: true,
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: isUrgent ? c.amberSoft : c.brandSoft,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: isUrgent ? c.amberBorder : c.brandBorder),
                    ),
                    child: Icon(Icons.notifications_active_outlined, size: 18, color: accentColor),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pengingat cicilan · ${s.displayMoney(inst.unpaidAmount)}',
                          style: kTabular.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            shadows: c.softNeonShadows,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          dueText,
                          style: TextStyle(fontSize: 11, color: c.inkSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text('Bayar', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white, shadows: c.activeNeonShadows)),
                ],
              ),
            )
          : Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: inst.overdueCount > 0 ? c.dangerSoft : c.amberSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: inst.overdueCount > 0 ? c.dangerBorder : c.amberBorder),
              ),
              child: Row(
                children: [
                  Icon(Icons.notifications_active_outlined, size: 18, color: accentColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pengingat cicilan · ${s.displayMoney(inst.unpaidAmount)}',
                          style: kTabular.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: accentColor),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          dueText,
                          style: TextStyle(fontSize: 11, color: c.inkSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text('Bayar', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: accentColor)),
                ],
              ),
            ),
    );
  }

  Widget _quickAction(AppColors c, IconData icon, String label, Color iconColor, VoidCallback onTap) {
    return Expanded(
      child: JellyTap(
        onTap: onTap,
        child: GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          radius: 14,
          softRim: true,
          child: Column(
            children: [
              Icon(icon, size: 18, color: c.isGlass ? Colors.white : iconColor, shadows: c.isGlass ? c.activeNeonShadows : null),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: c.isGlass ? Colors.white : c.inkPrimary,
                  shadows: c.isGlass ? c.softNeonShadows : null,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _subBox(AppColors c, String label, String val, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: c.inkSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(val, style: kTabular.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: color), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _inlineMetric(AppColors c, String label, String val, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: c.inkSecondary)),
        const SizedBox(height: 2),
        Text(val, style: kTabular.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: color), overflow: TextOverflow.ellipsis),
      ],
    );
  }
}
