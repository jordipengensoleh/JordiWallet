import 'package:material_ui/material_ui.dart';
import '../data/wallet_catalog.dart';
import '../state/wallet_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';
import '../widgets/transaction_sheets.dart';

class WalletDetailScreen extends StatelessWidget {
  final WalletStore store;
  final String walletId;

  const WalletDetailScreen({
    super.key,
    required this.store,
    required this.walletId,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return AnimatedBuilder(
      animation: store,
      builder: (ctx, _) {
        final meta = store.getWalletMeta(walletId);
        final bal = store.walletBalance(walletId);
        final isSavings = walletId == store.savingsWalletId;
        final sm = store.getSavingsMetrics();
        final txs = store.state.transactions.where((t) {
          return t.wallet == walletId || t.fromWallet == walletId || t.toWallet == walletId;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(meta.name),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.bgCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        WalletBadge(meta: meta, size: 42, radius: 12, fontSize: 12),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(meta.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                              Text(meta.badge, style: TextStyle(fontSize: 12, color: c.inkSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('Saldo saat ini', style: TextStyle(fontSize: 12, color: c.inkSecondary)),
                    const SizedBox(height: 2),
                    Text(
                      store.displayMoney(bal),
                      style: kTabular.copyWith(fontSize: 24, fontWeight: FontWeight.w600, color: c.inkPrimary),
                    ),
                    if (isSavings) ...[
                      const SizedBox(height: 8),
                      TonePill(
                        text: 'Dompet tabungan · Aman dipakai: ${store.displayMoney(sm.safeToSpend)}',
                        bg: c.brandSoft,
                        border: c.brandBorder,
                        fg: c.brandInk,
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: () => showTopupSheet(context, store, initialWallet: walletId),
                            child: const Text('+ Saldo'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => showExpenseSheet(context, store, initialWallet: walletId),
                            child: const Text('Keluar'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => showTransferSheet(context, store, initialFrom: walletId),
                            child: const Text('Pindah'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text('Riwayat ${meta.shortName} (${txs.length})', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.inkPrimary)),
              const SizedBox(height: 8),
              if (txs.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: c.bgCard, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.border)),
                  alignment: Alignment.center,
                  child: Text('Belum ada transaksi di dompet ini.', style: TextStyle(fontSize: 12, color: c.inkMuted)),
                )
              else
                ...txs.map((tx) {
                  final isOut = tx.type == 'expense' || (tx.type == 'transfer' && tx.fromWallet == walletId);
                  final subLabel = getIncomeSubTypeLabel(tx.incomeSubType);
                  final subText = tx.type == 'topup'
                      ? 'Tambah Saldo${subLabel.isEmpty ? '' : ' · $subLabel'} · ${formatShortDate(tx.date)}'
                      : tx.type == 'expense'
                          ? '${getExpenseCategory(tx.category).label} · ${formatShortDate(tx.date)}'
                          : tx.type == 'transfer'
                              ? '${store.getWalletMeta(tx.fromWallet).shortName} -> ${store.getWalletMeta(tx.toWallet).shortName} · ${formatShortDate(tx.date)}'
                              : '${subLabel.isEmpty ? 'Pemasukan' : subLabel} · ${formatShortDate(tx.date)}';
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: c.bgCard, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.border)),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(tx.note.isEmpty ? meta.name : tx.note, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: c.inkPrimary)),
                              const SizedBox(height: 2),
                              Text(subText, style: TextStyle(fontSize: 11, color: c.inkSecondary)),
                            ],
                          ),
                        ),
                        Text(
                          '${isOut ? '-' : '+'}${store.displayMoney(tx.amount)}',
                          style: kTabular.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isOut ? c.dangerInk : c.brandInk,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}
