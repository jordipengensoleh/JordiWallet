import 'package:material_ui/material_ui.dart';
import '../data/wallet_catalog.dart';
import '../models/wallet_models.dart';
import '../state/wallet_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';
import '../widgets/glass_ui.dart';

class WishlistScreen extends StatefulWidget {
  final WalletStore store;
  const WishlistScreen({super.key, required this.store});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  String _filter = 'all'; // all | pending | achieved

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final s = widget.store;
    final all = s.state.wishlist;
    final pending = all.where((w) => !w.isAchieved).toList();
    final achieved = all.where((w) => w.isAchieved).toList();
    final totalSafe = s.getTotalSafeSpendable();
    final items = _filter == 'pending' ? pending : (_filter == 'achieved' ? achieved : all);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Daftar keinginan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.inkPrimary)),
              const SizedBox(height: 2),
              Text('Dana siap pakai saat ini: ${s.displayMoney(totalSafe)}', style: kTabular.copyWith(fontSize: 12, color: c.brandInk)),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _openFormSheet(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah wishlist'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassCard(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  children: [
                    _tab(c, 'Semua (${all.length})', _filter == 'all', () => setState(() => _filter = 'all')),
                    _tab(c, 'Belum (${pending.length})', _filter == 'pending', () => setState(() => _filter = 'pending')),
                    _tab(c, 'Tercapai (${achieved.length})', _filter == 'achieved', () => setState(() => _filter = 'achieved')),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text('Belum ada daftar wishlist.', style: TextStyle(fontSize: 12, color: c.inkMuted)),
                )
              else
                ...items.map((item) => _card(context, c, s, item, totalSafe)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _card(BuildContext context, AppColors c, WalletStore s, WishlistItem item, int totalSafe) {
    final cat = getWishlistCategory(item.category);
    final canAfford = totalSafe >= item.price;
    final pct = item.price > 0 ? (totalSafe / item.price).clamp(0.0, 1.0) : 1.0;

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
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: c.bgCard, borderRadius: BorderRadius.circular(10), border: Border.all(color: c.border)),
                child: Icon(cat.icon, size: 18, color: c.inkSecondary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                    Text(s.displayMoney(item.price), style: kTabular.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: c.brandInk)),
                  ],
                ),
              ),
              if (item.isAchieved)
                TonePill(text: 'Tercapai', bg: c.brandSoft, border: c.brandBorder, fg: c.brandInk)
              else
                TonePill(
                  text: canAfford ? 'Aman dibeli' : 'Kurang ${s.displayMoney(item.price - totalSafe)}',
                  bg: canAfford ? c.brandSoft : c.amberSoft,
                  border: canAfford ? c.brandBorder : c.amberBorder,
                  fg: canAfford ? c.brandInk : c.amberInk,
                ),
            ],
          ),
          if (!item.isAchieved) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: pct, minHeight: 5, backgroundColor: c.bgCard, color: canAfford ? c.brand : const Color(0xFFB45309)),
            ),
          ],
          if (item.notes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(item.notes, style: TextStyle(fontSize: 11, color: c.inkSecondary)),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              if (!item.isAchieved)
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 36)),
                    onPressed: () => _openAchieveSheet(context, item),
                    child: const Text('Tandai tercapai'),
                  ),
                ),
              IconButton(
                icon: Icon(Icons.edit_outlined, size: 18, color: c.inkSecondary),
                onPressed: () => _openFormSheet(context, existing: item),
              ),
              IconButton(
                icon: Icon(Icons.delete_outline, size: 18, color: c.dangerInk),
                onPressed: () async {
                  final ok = await showConfirmDialog(
                    context,
                    title: 'Hapus wishlist?',
                    message: '"${item.title}" akan dihapus dari daftar.',
                    confirmLabel: 'Hapus',
                  );
                  if (ok) s.deleteWishlist(item.id);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tab(AppColors c, String text, bool active, VoidCallback onTap) {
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
                      fontSize: 11,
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
                    fontSize: 11,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    color: active ? Colors.white : c.inkSecondary,
                  ),
                ),
              ),
      ),
    );
  }

  Future<void> _openFormSheet(BuildContext context, {WishlistItem? existing}) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final priceCtrl = TextEditingController(text: existing != null ? formatRupiah(existing.price, includePrefix: false) : '');
    final noteCtrl = TextEditingController(text: existing?.notes ?? '');
    var category = existing?.category ?? 'gadget';

    return showAppBottomSheet(
      context,
      StatefulBuilder(
        builder: (ctx, setSheetState) {
          final c = AppColors.of(ctx);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetHeader(
                title: existing == null ? 'Tambah wishlist' : 'Edit wishlist',
                subtitle: 'Target barang berdasarkan dana siap pakai',
                icon: Icons.card_giftcard_outlined,
                iconBg: c.brandSoft,
                iconBorder: c.brandBorder,
                iconFg: c.brandInk,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nama barang', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                    const SizedBox(height: 6),
                    TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: 'Headset, Sepatu lari')),
                    const SizedBox(height: 14),
                    RupiahField(controller: priceCtrl, label: 'Estimasi harga (Rp)'),
                    const SizedBox(height: 14),
                    Text('Kategori', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: kWishlistCategories.map((wc) {
                        final sel = category == wc.id;
                        return ChoiceChip(
                          label: Text(wc.label, style: const TextStyle(fontSize: 12)),
                          selected: sel,
                          onSelected: (_) => setSheetState(() => category = wc.id),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Text('Catatan (opsional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                    const SizedBox(height: 6),
                    TextField(controller: noteCtrl),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          final err = widget.store.saveWishlist(
                            editId: existing?.id,
                            title: titleCtrl.text,
                            price: parseRupiah(priceCtrl.text),
                            category: category,
                            notes: noteCtrl.text,
                          );
                          if (err != null) {
                            showAppSnack(context, err, isError: true);
                            return;
                          }
                          Navigator.of(ctx).pop();
                          showAppSnack(context, existing == null ? 'Wishlist ditambahkan.' : 'Wishlist diperbarui.');
                        },
                        child: const Text('Simpan wishlist'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openAchieveSheet(BuildContext context, WishlistItem item) {
    final ids = widget.store.orderedActiveWalletIds;
    var wallet = ids.first;
    var deduct = true;

    return showAppBottomSheet(
      context,
      StatefulBuilder(
        builder: (ctx, setSheetState) {
          final c = AppColors.of(ctx);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetHeader(
                title: 'Tandai tercapai',
                subtitle: '${item.title} (${formatRupiah(item.price)})',
                icon: Icons.check_circle_outline,
                iconBg: c.brandSoft,
                iconBorder: c.brandBorder,
                iconFg: c.brandInk,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('Catat sebagai pengeluaran & potong saldo', style: TextStyle(fontSize: 13, color: c.inkPrimary)),
                      value: deduct,
                      onChanged: (v) => setSheetState(() => deduct = v),
                    ),
                    if (deduct) ...[
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: wallet,
                        items: ids
                            .map((id) => DropdownMenuItem(
                                  value: id,
                                  child: Text('${widget.store.getWalletMeta(id).name} (${formatRupiah(widget.store.walletBalance(id))})',
                                      style: const TextStyle(fontSize: 13)),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setSheetState(() => wallet = v);
                        },
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          final err = widget.store.achieveWishlist(
                            wishlistId: item.id,
                            recordAsExpense: deduct,
                            wallet: wallet,
                          );
                          if (err != null) {
                            showAppSnack(context, err, isError: true);
                            return;
                          }
                          Navigator.of(ctx).pop();
                          showAppSnack(context, 'Wishlist "${item.title}" ditandai tercapai.');
                        },
                        child: const Text('Konfirmasi tercapai'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
