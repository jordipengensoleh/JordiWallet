import 'package:material_ui/material_ui.dart';
import '../data/wallet_catalog.dart';
import '../models/wallet_models.dart';
import '../state/wallet_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'common_widgets.dart';
import 'glass_ui.dart';

// ==========================================================
// 1. TAMBAH SALDO SHEET (WITH JENIS PEMASUKAN: UTAMA / PASIF)
// ==========================================================
Future<void> showTopupSheet(BuildContext context, WalletStore store, {String? initialWallet}) {
  return showAppBottomSheet(
    context,
    _TopupSheet(store: store, initialWallet: initialWallet),
  );
}

class _TopupSheet extends StatefulWidget {
  final WalletStore store;
  final String? initialWallet;
  const _TopupSheet({required this.store, this.initialWallet});

  @override
  State<_TopupSheet> createState() => _TopupSheetState();
}

class _TopupSheetState extends State<_TopupSheet> {
  String _incomeSubType = 'utama';
  late String _walletId;
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final ids = widget.store.orderedActiveWalletIds;
    _walletId = (widget.initialWallet != null && ids.contains(widget.initialWallet))
        ? widget.initialWallet!
        : ids.first;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final ids = widget.store.orderedActiveWalletIds;
    final curBal = widget.store.walletBalance(_walletId);
    final addVal = parseRupiah(_amountCtrl.text);
    final walletMeta = widget.store.getWalletMeta(_walletId);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetHeader(
          title: 'Tambah saldo dompet',
          subtitle: 'Pilih jenis pemasukan dan dompet tujuan',
          icon: Icons.add_circle_outline,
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
                Text('1. Jenis pemasukan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: SelectableCardBox(
                        selected: _incomeSubType == 'utama',
                        onTap: () => setState(() => _incomeSubType = 'utama'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Utama',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: c.isGlass ? (_incomeSubType == 'utama' ? Colors.white : c.inkInactive) : c.inkPrimary,
                                shadows: (c.isGlass && _incomeSubType == 'utama') ? c.activeNeonShadows : null,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Gaji atau pemasukan rutin',
                              style: TextStyle(
                                fontSize: 11,
                                color: c.isGlass ? (_incomeSubType == 'utama' ? const Color(0xFFDCE6F7) : c.inkMuted) : c.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SelectableCardBox(
                        selected: _incomeSubType == 'pasif',
                        onTap: () => setState(() => _incomeSubType = 'pasif'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pasif',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: c.isGlass ? (_incomeSubType == 'pasif' ? Colors.white : c.inkInactive) : c.inkPrimary,
                                shadows: (c.isGlass && _incomeSubType == 'pasif') ? c.activeNeonShadows : null,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Bonus, sampingan, hadiah',
                              style: TextStyle(
                                fontSize: 11,
                                color: c.isGlass ? (_incomeSubType == 'pasif' ? const Color(0xFFDCE6F7) : c.inkMuted) : c.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('2. Pilih dompet tujuan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 8),
                _WalletGridPicker(
                  store: widget.store,
                  walletIds: ids,
                  selectedId: _walletId,
                  onSelect: (id) => setState(() => _walletId = id),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.bgSubtle,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Saldo saat ini', style: TextStyle(fontSize: 12, color: c.inkSecondary)),
                      Text(formatRupiah(curBal), style: kTabular.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                RupiahField(
                  controller: _amountCtrl,
                  label: '3. Nominal ditambahkan (Rp)',
                  presets: const [50000, 100000, 500000, 1000000],
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.brandSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.brandBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Estimasi saldo akhir', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: c.brandInk)),
                            const SizedBox(height: 2),
                            Text(walletMeta.name, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.brandInk)),
                          ],
                        ),
                      ),
                      Text(
                        formatRupiah(curBal + addVal),
                        style: kTabular.copyWith(fontSize: 16, fontWeight: FontWeight.w600, color: c.brandInk),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text('4. Keterangan (opsional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 6),
                TextField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(hintText: 'Saldo awal, setor tunai, bonus'),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _submit,
                    child: const Text('Simpan saldo'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _submit() {
    final amount = parseRupiah(_amountCtrl.text);
    final err = widget.store.addTopup(
      wallet: _walletId,
      amount: amount,
      incomeSubType: _incomeSubType,
      note: _noteCtrl.text,
    );
    if (err != null) {
      showAppSnack(context, err, isError: true);
      return;
    }
    final label = getIncomeSubTypeLabel(_incomeSubType);
    Navigator.of(context).pop();
    showAppSnack(context, 'Saldo ${widget.store.getWalletMeta(_walletId).name} bertambah ${formatRupiah(amount)} ($label).');
  }
}

// ==========================================================
// 2. CATAT PENGELUARAN SHEET
// ==========================================================
Future<void> showExpenseSheet(BuildContext context, WalletStore store, {String? initialWallet}) {
  return showAppBottomSheet(context, _ExpenseSheet(store: store, initialWallet: initialWallet));
}

class _ExpenseSheet extends StatefulWidget {
  final WalletStore store;
  final String? initialWallet;
  const _ExpenseSheet({required this.store, this.initialWallet});

  @override
  State<_ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends State<_ExpenseSheet> {
  late String _walletId;
  String _category = 'makan';
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    final ids = widget.store.orderedActiveWalletIds;
    _walletId = (widget.initialWallet != null && ids.contains(widget.initialWallet))
        ? widget.initialWallet!
        : ids.first;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final ids = widget.store.orderedActiveWalletIds;
    final amount = parseRupiah(_amountCtrl.text);
    final bal = widget.store.walletBalance(_walletId);
    final isSavWallet = _walletId == widget.store.savingsWalletId;
    final sm = widget.store.getSavingsMetrics();

    Widget? warning;
    if (amount > bal) {
      warning = Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: c.amberSoft, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.amberBorder)),
        child: Text(
          'Saldo ${widget.store.getWalletMeta(_walletId).name} (${formatRupiah(bal)}) tidak mencukupi.',
          style: TextStyle(fontSize: 12, color: c.amberInk),
        ),
      );
    } else if (isSavWallet && amount > 0 && amount > sm.safeToSpend) {
      warning = Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: c.dangerSoft, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.dangerBorder)),
        child: Text(
          'Batas aman ${sm.savingsWalletName} hanya ${formatRupiah(sm.safeToSpend)}. Pengeluaran ini menyentuh tabungan ${formatRupiah(amount - sm.safeToSpend)}.',
          style: TextStyle(fontSize: 12, color: c.dangerInk),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetHeader(
          title: 'Catat pengeluaran',
          subtitle: 'Saldo dompet otomatis terpotong',
          icon: Icons.arrow_upward,
          iconBg: c.dangerSoft,
          iconBorder: c.dangerBorder,
          iconFg: c.dangerInk,
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('1. Bayar dari dompet', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 8),
                _WalletGridPicker(
                  store: widget.store,
                  walletIds: ids,
                  selectedId: _walletId,
                  showSavingsSafe: true,
                  onSelect: (id) => setState(() => _walletId = id),
                ),
                const SizedBox(height: 16),
                RupiahField(
                  controller: _amountCtrl,
                  label: '2. Nominal pengeluaran (Rp)',
                  presets: const [15000, 25000, 50000, 100000],
                  onChanged: (_) => setState(() {}),
                ),
                if (warning != null) ...[
                  const SizedBox(height: 12),
                  warning,
                ],
                const SizedBox(height: 16),
                Text('3. Kategori', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: kExpenseCategories.map((cat) {
                    final sel = _category == cat.id;
                    return GlassChip(
                      label: cat.label,
                      icon: cat.icon,
                      selected: sel,
                      onTap: () => setState(() => _category = cat.id),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('4. Tanggal', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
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
                              child: Text(formatDateInputStr(_date), style: kTabular.copyWith(fontSize: 12, color: c.inkPrimary)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 7,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Catatan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _noteCtrl,
                            decoration: const InputDecoration(hintText: 'Makan siang, bensin'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: c.danger),
                    onPressed: _submit,
                    child: const Text('Simpan pengeluaran'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _submit() {
    final amount = parseRupiah(_amountCtrl.text);
    final err = widget.store.addExpense(
      wallet: _walletId,
      amount: amount,
      category: _category,
      note: _noteCtrl.text,
      date: _date,
    );
    if (err != null) {
      showAppSnack(context, err, isError: true);
      return;
    }
    Navigator.of(context).pop();
    showAppSnack(context, 'Pengeluaran ${formatRupiah(amount)} tercatat.');
  }
}

// ==========================================================
// 3. CATAT PEMASUKAN (+ BAGI GAJI OTOMATIS) SHEET
// ==========================================================
Future<void> showIncomeSheet(BuildContext context, WalletStore store, {String? initialWallet}) {
  return showAppBottomSheet(context, _IncomeSheet(store: store, initialWallet: initialWallet));
}

class _IncomeSheet extends StatefulWidget {
  final WalletStore store;
  final String? initialWallet;
  const _IncomeSheet({required this.store, this.initialWallet});

  @override
  State<_IncomeSheet> createState() => _IncomeSheetState();
}

class _IncomeSheetState extends State<_IncomeSheet> {
  String _incomeType = 'gaji';
  late String _walletId;
  bool _enableSplit = false;
  String? _splitWallet1;
  String? _splitWallet2;
  final _amountCtrl = TextEditingController();
  final _split1Ctrl = TextEditingController();
  final _split2Ctrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final ids = widget.store.orderedActiveWalletIds;
    _walletId = (widget.initialWallet != null && ids.contains(widget.initialWallet))
        ? widget.initialWallet!
        : ids.first;
    final others = ids.where((w) => w != _walletId).toList();
    if (others.isNotEmpty) _splitWallet1 = others.first;
    if (others.length > 1) _splitWallet2 = others[1];
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _split1Ctrl.dispose();
    _split2Ctrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final ids = widget.store.orderedActiveWalletIds;
    final total = parseRupiah(_amountCtrl.text);
    final a1 = (_enableSplit && _splitWallet1 != _walletId) ? parseRupiah(_split1Ctrl.text) : 0;
    final a2 = (_enableSplit && _splitWallet2 != _walletId) ? parseRupiah(_split2Ctrl.text) : 0;
    final remain = total - a1 - a2;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetHeader(
          title: 'Catat pemasukan',
          subtitle: 'Gaji tetap, bonus, atau bagi gaji otomatis',
          icon: Icons.arrow_downward,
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
                Text('1. Jenis pemasukan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: SelectableCardBox(
                        selected: _incomeType == 'gaji',
                        onTap: () => setState(() => _incomeType = 'gaji'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Gaji tetap',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: c.isGlass ? (_incomeType == 'gaji' ? Colors.white : c.inkInactive) : c.inkPrimary,
                                shadows: (c.isGlass && _incomeType == 'gaji') ? c.activeNeonShadows : null,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Pemasukan rutin bulanan',
                              style: TextStyle(
                                fontSize: 11,
                                color: c.isGlass ? (_incomeType == 'gaji' ? const Color(0xFFDCE6F7) : c.inkMuted) : c.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SelectableCardBox(
                        selected: _incomeType == 'pasif',
                        onTap: () => setState(() {
                          _incomeType = 'pasif';
                          _enableSplit = false;
                        }),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tambahan / Pasif',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: c.isGlass ? (_incomeType == 'pasif' ? Colors.white : c.inkInactive) : c.inkPrimary,
                                shadows: (c.isGlass && _incomeType == 'pasif') ? c.activeNeonShadows : null,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Bonus, sampingan, hadiah',
                              style: TextStyle(
                                fontSize: 11,
                                color: c.isGlass ? (_incomeType == 'pasif' ? const Color(0xFFDCE6F7) : c.inkMuted) : c.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('2. Masuk ke dompet', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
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
                  controller: _amountCtrl,
                  label: '3. Nominal pemasukan (Rp)',
                  presets: const [100000, 500000, 1000000, 2000000],
                  onChanged: (_) => setState(() {}),
                ),
                if (_incomeType == 'gaji' && ids.length >= 2) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Bagi gaji otomatis ke dompet lain', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.inkPrimary)),
                            Switch(
                              value: _enableSplit,
                              onChanged: (v) => setState(() => _enableSplit = v),
                            ),
                          ],
                        ),
                        if (_enableSplit) ...[
                          const SizedBox(height: 8),
                          _splitRow(ids, _splitWallet1, (v) => setState(() => _splitWallet1 = v), _split1Ctrl, 'Dompet tujuan 1'),
                          const SizedBox(height: 8),
                          _splitRow(ids, _splitWallet2, (v) => setState(() => _splitWallet2 = v), _split2Ctrl, 'Dompet tujuan 2'),
                          const SizedBox(height: 8),
                          Text(
                            'Sisa di ${widget.store.getWalletMeta(_walletId).name}: ${formatRupiah(remain)}',
                            style: kTabular.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: remain < 0 ? c.dangerInk : c.brandInk,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Text('4. Catatan (opsional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 6),
                TextField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(hintText: 'Gaji bulan ini, bonus proyek'),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _submit,
                    child: const Text('Simpan pemasukan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _splitRow(
    List<String> ids,
    String? selected,
    ValueChanged<String?> onSelect,
    TextEditingController ctrl,
    String hint,
  ) {
    final safeVal = (selected != null && ids.contains(selected)) ? selected : ids.first;
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: DropdownButtonFormField<String>(
            initialValue: safeVal,
            isExpanded: true,
            items: ids
                .map((id) => DropdownMenuItem(
                      value: id,
                      child: Text(widget.store.getWalletMeta(id).shortName, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                    ))
                .toList(),
            onChanged: onSelect,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 6,
          child: TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            inputFormatters: [RupiahInputFormatter()],
            style: kTabular.copyWith(fontSize: 13),
            decoration: InputDecoration(prefixText: 'Rp ', hintText: hint),
            onChanged: (_) => setState(() {}),
          ),
        ),
      ],
    );
  }

  void _submit() {
    final amount = parseRupiah(_amountCtrl.text);
    final err = widget.store.addIncome(
      wallet: _walletId,
      amount: amount,
      incomeSubType: _incomeType,
      note: _noteCtrl.text,
      enableSplit: _enableSplit,
      splitTarget1: _splitWallet1,
      splitAmount1: parseRupiah(_split1Ctrl.text),
      splitTarget2: _splitWallet2,
      splitAmount2: parseRupiah(_split2Ctrl.text),
    );
    if (err != null) {
      showAppSnack(context, err, isError: true);
      return;
    }
    Navigator.of(context).pop();
    showAppSnack(context, 'Pemasukan ${formatRupiah(amount)} tersimpan.');
  }
}

// ==========================================================
// 4. TRANSFER ANTAR DOMPET SHEET
// ==========================================================
Future<void> showTransferSheet(BuildContext context, WalletStore store, {String? initialFrom}) {
  if (store.orderedActiveWalletIds.length < 2) {
    showAppSnack(context, 'Aktifkan minimal 2 dompet untuk transfer.', isWarning: true);
    return Future.value();
  }
  return showAppBottomSheet(context, _TransferSheet(store: store, initialFrom: initialFrom));
}

class _TransferSheet extends StatefulWidget {
  final WalletStore store;
  final String? initialFrom;
  const _TransferSheet({required this.store, this.initialFrom});

  @override
  State<_TransferSheet> createState() => _TransferSheetState();
}

class _TransferSheetState extends State<_TransferSheet> {
  late String _fromId;
  late String _toId;
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final ids = widget.store.orderedActiveWalletIds;
    _fromId = (widget.initialFrom != null && ids.contains(widget.initialFrom)) ? widget.initialFrom! : ids.first;
    _toId = ids.firstWhere((id) => id != _fromId, orElse: () => ids.last);
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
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
          title: 'Pindah dana antar dompet',
          subtitle: 'Transfer antar bank, e-wallet, atau tunai',
          icon: Icons.swap_horiz,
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
                Text('1. Dari dompet', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _fromId,
                  items: ids
                      .map((id) => DropdownMenuItem(
                            value: id,
                            child: Text('${widget.store.getWalletMeta(id).name} (${formatRupiah(widget.store.walletBalance(id))})',
                                style: const TextStyle(fontSize: 13)),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _fromId = v);
                  },
                ),
                const SizedBox(height: 12),
                Text('2. Ke dompet', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _toId,
                  items: ids
                      .map((id) => DropdownMenuItem(
                            value: id,
                            child: Text('${widget.store.getWalletMeta(id).name} (${formatRupiah(widget.store.walletBalance(id))})',
                                style: const TextStyle(fontSize: 13)),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _toId = v);
                  },
                ),
                const SizedBox(height: 16),
                RupiahField(
                  controller: _amountCtrl,
                  label: '3. Nominal pindah (Rp)',
                  presets: const [50000, 100000, 500000, 1000000],
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                Text('4. Catatan (opsional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                const SizedBox(height: 6),
                TextField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(hintText: 'Isi e-wallet, pindah tabungan'),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _submit,
                    child: const Text('Pindahkan saldo'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _submit() {
    final amount = parseRupiah(_amountCtrl.text);
    final err = widget.store.addTransfer(
      fromWallet: _fromId,
      toWallet: _toId,
      amount: amount,
      note: _noteCtrl.text,
    );
    if (err != null) {
      showAppSnack(context, err, isError: true);
      return;
    }
    Navigator.of(context).pop();
    showAppSnack(context, 'Transfer ${formatRupiah(amount)} berhasil.');
  }
}

// ==========================================================
// 5. EDIT TRANSAKSI SHEET
// ==========================================================
Future<void> showEditTransactionSheet(BuildContext context, WalletStore store, WalletTransaction tx) {
  return showAppBottomSheet(context, _EditTxSheet(store: store, tx: tx));
}

class _EditTxSheet extends StatefulWidget {
  final WalletStore store;
  final WalletTransaction tx;
  const _EditTxSheet({required this.store, required this.tx});

  @override
  State<_EditTxSheet> createState() => _EditTxSheetState();
}

class _EditTxSheetState extends State<_EditTxSheet> {
  late TextEditingController _amountCtrl;
  late TextEditingController _noteCtrl;
  late DateTime _date;
  String? _wallet;
  String? _fromWallet;
  String? _toWallet;
  String? _category;
  String? _incomeSubType;

  @override
  void initState() {
    super.initState();
    _amountCtrl = TextEditingController(text: formatRupiah(widget.tx.amount, includePrefix: false));
    _noteCtrl = TextEditingController(text: widget.tx.note);
    _date = DateTime.tryParse(widget.tx.date)?.toLocal() ?? DateTime.now();
    _wallet = widget.tx.wallet;
    _fromWallet = widget.tx.fromWallet;
    _toWallet = widget.tx.toWallet;
    _category = widget.tx.category ?? 'lainnya';
    _incomeSubType = widget.tx.incomeSubType ?? (widget.tx.type == 'topup' ? 'utama' : 'gaji');
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final ids = widget.store.allHistoricalWalletIds;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetHeader(
          title: 'Edit transaksi',
          subtitle: 'Saldo dompet otomatis menyesuaikan',
          icon: Icons.edit_outlined,
          iconBg: c.tealSoft,
          iconBorder: c.tealBorder,
          iconFg: c.tealInk,
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RupiahField(controller: _amountCtrl, label: 'Nominal (Rp)'),
                const SizedBox(height: 16),
                if (widget.tx.type == 'transfer') ...[
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Dari dompet', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              initialValue: ids.contains(_fromWallet) ? _fromWallet : ids.first,
                              isExpanded: true,
                              items: ids
                                  .map((id) => DropdownMenuItem(value: id, child: Text(widget.store.getWalletMeta(id).shortName, style: const TextStyle(fontSize: 12))))
                                  .toList(),
                              onChanged: (v) => setState(() => _fromWallet = v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Ke dompet', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              initialValue: ids.contains(_toWallet) ? _toWallet : ids.last,
                              isExpanded: true,
                              items: ids
                                  .map((id) => DropdownMenuItem(value: id, child: Text(widget.store.getWalletMeta(id).shortName, style: const TextStyle(fontSize: 12))))
                                  .toList(),
                              onChanged: (v) => setState(() => _toWallet = v),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  Text('Dompet', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: ids.contains(_wallet) ? _wallet : ids.first,
                    items: ids
                        .map((id) => DropdownMenuItem(value: id, child: Text(widget.store.getWalletMeta(id).name, style: const TextStyle(fontSize: 13))))
                        .toList(),
                    onChanged: (v) => setState(() => _wallet = v),
                  ),
                  const SizedBox(height: 16),
                  if (widget.tx.type == 'expense') ...[
                    Text('Kategori pengeluaran', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      items: kExpenseCategories
                          .map((cat) => DropdownMenuItem(value: cat.id, child: Text(cat.label, style: const TextStyle(fontSize: 13))))
                          .toList(),
                      onChanged: (v) => setState(() => _category = v),
                    ),
                  ] else ...[
                    Text('Jenis pemasukan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: const ['utama', 'pasif', 'gaji'].contains(_incomeSubType) ? _incomeSubType : 'utama',
                      items: const [
                        DropdownMenuItem(value: 'utama', child: Text('Utama', style: TextStyle(fontSize: 13))),
                        DropdownMenuItem(value: 'pasif', child: Text('Pasif', style: TextStyle(fontSize: 13))),
                        DropdownMenuItem(value: 'gaji', child: Text('Gaji', style: TextStyle(fontSize: 13))),
                      ],
                      onChanged: (v) => setState(() => _incomeSubType = v),
                    ),
                  ],
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tanggal', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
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
                              child: Text(formatDateInputStr(_date), style: kTabular.copyWith(fontSize: 12, color: c.inkPrimary)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 7,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Catatan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: c.inkSecondary)),
                          const SizedBox(height: 6),
                          TextField(controller: _noteCtrl),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _submit,
                    child: const Text('Simpan perubahan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _submit() {
    final err = widget.store.editTransaction(
      txId: widget.tx.id,
      newAmount: parseRupiah(_amountCtrl.text),
      note: _noteCtrl.text,
      date: _date,
      wallet: _wallet,
      fromWallet: _fromWallet,
      toWallet: _toWallet,
      category: _category,
      incomeSubType: _incomeSubType,
    );
    if (err != null) {
      showAppSnack(context, err, isError: true);
      return;
    }
    Navigator.of(context).pop();
    showAppSnack(context, 'Transaksi diperbarui.');
  }
}

class _WalletGridPicker extends StatelessWidget {
  final WalletStore store;
  final List<String> walletIds;
  final String selectedId;
  final bool showSavingsSafe;
  final ValueChanged<String> onSelect;

  const _WalletGridPicker({
    required this.store,
    required this.walletIds,
    required this.selectedId,
    required this.onSelect,
    this.showSavingsSafe = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final savId = store.savingsWalletId;
    final sm = showSavingsSafe ? store.getSavingsMetrics() : null;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: walletIds.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 2.15,
      ),
      itemBuilder: (ctx, i) {
        final wid = walletIds[i];
        final meta = store.getWalletMeta(wid);
        final bal = store.walletBalance(wid);
        final sel = wid == selectedId;
        final titleColor = c.isGlass ? (sel ? Colors.white : c.inkInactive) : c.inkPrimary;
        final balColor = c.isGlass ? (sel ? Colors.white : c.inkMuted) : c.inkSecondary;
        final neon = (c.isGlass && sel) ? c.activeNeonShadows : null;
        return SelectableCardBox(
          selected: sel,
          padding: const EdgeInsets.all(10),
          onTap: () => onSelect(wid),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  WalletBadge(meta: meta, size: 22, radius: 6, fontSize: 8),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      meta.shortName,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: titleColor, shadows: neon),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                formatRupiah(bal),
                style: kTabular.copyWith(fontSize: 11, fontWeight: sel ? FontWeight.w600 : FontWeight.w500, color: balColor, shadows: neon),
                overflow: TextOverflow.ellipsis,
              ),
              if (showSavingsSafe && wid == savId && sm != null)
                Text(
                  'Aman: ${formatRupiah(sm.safeToSpend)}',
                  style: kTabular.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: c.isGlass ? (sel ? const Color(0xFFE2EEFF) : c.inkMuted) : c.brandInk,
                    shadows: neon,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        );
      },
    );
  }
}
