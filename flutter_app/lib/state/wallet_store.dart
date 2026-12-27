import 'dart:async';
import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/wallet_catalog.dart';
import '../models/wallet_models.dart';
import '../services/gemini_service.dart';
import '../services/supabase_service.dart';
import '../services/widget_bridge.dart';
import '../utils/formatters.dart';

const String _kStorageKey = 'my_local_wallet_v1';
const String _kGeminiKeyStorage = 'dompet_jordi_gemini_api_key';
const String _kAiChatStorage = 'dompet_jordi_ai_chat_history';
const String _kSupabaseSessionStorage = 'dompet_jordi_supabase_session';
const String _kSupabaseMetaStorage = 'dompet_jordi_supabase_meta';
const String _kWidgetStyleStorage = 'dompet_jordi_widget_style_v2';
const int kMaxFavoriteWallets = 4;

class FinancialHealth {
  final SavingsMetrics sm;
  final InstallmentSummary inst;
  final int monthIncome;
  final int monthExpense;
  final Map<String, int> categoryTotals;
  final String? topCategoryKey;
  final int topCategoryVal;
  final int totalSafe;
  final String statusLevel; // safe | warning | danger
  final String message;

  const FinancialHealth({
    required this.sm,
    required this.inst,
    required this.monthIncome,
    required this.monthExpense,
    required this.categoryTotals,
    required this.topCategoryKey,
    required this.topCategoryVal,
    required this.totalSafe,
    required this.statusLevel,
    required this.message,
  });
}

class WalletStore extends ChangeNotifier {
  SharedPreferences? _prefs;
  bool isInitialized = false;

  WalletState state = WalletState.initial();
  String geminiApiKey = '';
  List<AiChatMessage> aiChatHistory = [];
  bool isAiLoading = false;
  String aiLoadingStatus = 'Menganalisis data keuanganmu...';
  AiReplyQuote? activeAiReply;

  SupabaseSession? supabaseSession;
  bool autoBackupEnabled = true;
  String? lastCloudBackupAt;
  String cloudSyncStatus = 'idle'; // idle | syncing | offline | error
  bool isCloudAuthBusy = false;
  String widgetStyle = 'auto'; // auto | light | dark | soft_gradient | modern_glass | emerald

  Timer? _autoBackupTimer;
  bool _syncInFlight = false;
  bool _pendingSync = false;
  int _idSeq = 0;

  String _nextId(String prefix) => '${prefix}_${DateTime.now().millisecondsSinceEpoch}_${++_idSeq}';

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _loadState();
    geminiApiKey = (_prefs?.getString(_kGeminiKeyStorage) ?? '').trim();
    final savedWStyle = _prefs?.getString(_kWidgetStyleStorage);
    const validWidgetStyles = ['auto', 'light', 'dark', 'soft_gradient', 'modern_glass', 'emerald'];
    if (savedWStyle != null && validWidgetStyles.contains(savedWStyle)) {
      widgetStyle = savedWStyle;
    } else {
      widgetStyle = 'auto';
    }
    _loadAiChat();
    _loadSupabaseLocal();
    isInitialized = true;
    notifyListeners();
    unawaited(syncHomeWidget());
    unawaited(syncDueReminders());
  }

  void _loadState() {
    final raw = _prefs?.getString(_kStorageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          state = WalletState.fromJson(Map<String, dynamic>.from(decoded));
          return;
        }
      } catch (_) {}
    }
    state = WalletState.initial();
    _persistState(skipCloud: true);
  }

  void _persistState({bool skipCloud = false}) {
    _prefs?.setString(_kStorageKey, jsonEncode(state.toJson()));
    unawaited(syncHomeWidget());
    unawaited(syncDueReminders());
    if (!skipCloud) {
      _scheduleAutoBackup();
    }
  }

  void _loadAiChat() {
    final raw = _prefs?.getString(_kAiChatStorage);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List && decoded.isNotEmpty) {
          aiChatHistory = decoded
              .whereType<Map>()
              .map((e) => AiChatMessage.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          return;
        }
      } catch (_) {}
    }
    aiChatHistory = [_buildInitialAiGreeting()];
  }

  void _saveAiChat() {
    final slice = aiChatHistory.length > 24
        ? aiChatHistory.sublist(aiChatHistory.length - 24)
        : aiChatHistory;
    _prefs?.setString(_kAiChatStorage, jsonEncode(slice.map((m) => m.toJson()).toList()));
  }

  void _loadSupabaseLocal() {
    final rawSession = _prefs?.getString(_kSupabaseSessionStorage);
    if (rawSession != null && rawSession.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawSession);
        if (decoded is Map) {
          supabaseSession = SupabaseSession.fromJson(Map<String, dynamic>.from(decoded));
        }
      } catch (_) {}
    }
    final rawMeta = _prefs?.getString(_kSupabaseMetaStorage);
    if (rawMeta != null && rawMeta.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawMeta);
        if (decoded is Map) {
          autoBackupEnabled = decoded['autoBackup'] != false;
          lastCloudBackupAt = decoded['lastBackupAt']?.toString();
        }
      } catch (_) {}
    }
  }

  void _saveSupabaseSession(SupabaseSession? session) {
    supabaseSession = session;
    if (session == null) {
      _prefs?.remove(_kSupabaseSessionStorage);
    } else {
      _prefs?.setString(_kSupabaseSessionStorage, jsonEncode(session.toJson()));
    }
  }

  void _saveSupabaseMeta() {
    _prefs?.setString(
      _kSupabaseMetaStorage,
      jsonEncode({'autoBackup': autoBackupEnabled, 'lastBackupAt': lastCloudBackupAt}),
    );
  }

  String get effectiveWidgetStyle => widgetStyle == 'auto' ? state.theme : widgetStyle;

  void setWidgetStyle(String style) {
    final normalized = style == 'glass' ? 'modern_glass' : style;
    const valid = ['auto', 'light', 'dark', 'soft_gradient', 'modern_glass', 'emerald'];
    if (!valid.contains(normalized)) return;
    widgetStyle = normalized;
    _prefs?.setString(_kWidgetStyleStorage, normalized);
    notifyListeners();
    unawaited(syncHomeWidget());
  }

  Future<void> syncHomeWidget() async {
    final health = evaluateFinancialHealth();
    final sm = health.sm;
    final inst = health.inst;
    final bills = getMonthlyBillsSummary();
    // Always send real formatted amounts + hideBalance flag so widget's own eye button can mask/unmask natively
    final total = formatRupiah(getTotalAllBalance());
    final safe = formatRupiah(health.totalSafe);
    final unpaid = inst.unpaidAmount > 0 ? formatRupiah(inst.unpaidAmount) : 'Lunas';
    final instMeta = inst.billCount == 0
        ? (bills.unpaidCount > 0 ? '${bills.unpaidCount} tagihan bulanan belum dibayar' : 'Belum ada cicilan bulan ini')
        : inst.unpaidCount > 0
            ? '${inst.unpaidCount} cicilan belum dibayar bulan ini'
            : 'Semua ${inst.billCount} cicilan bulan ini lunas';

    final favIds = state.favoriteWallets.where((id) => state.activeWallets.contains(id)).take(4).toList();
    final favNames = favIds.map((id) => getWalletMeta(id).shortName).toList();
    final favBalances = favIds.map((id) => formatRupiah(walletBalance(id))).toList();

    final instRatio = inst.billCount == 0 ? '0/0 bulan ini' : '${inst.paidCount}/${inst.billCount} dibayar bulan ini';
    final nextDue = inst.nextDue == null
        ? (inst.billCount > 0 ? 'Semua lunas' : 'Tidak ada')
        : '${inst.nextDue!.item.name} · ${inst.nextDue!.status.daysToDue < 0 ? 'Telat ${inst.nextDue!.status.daysToDue.abs()}h' : (inst.nextDue!.status.daysToDue == 0 ? 'Hari ini' : 'H-${inst.nextDue!.status.daysToDue}')}';

    final pendingWish = state.wishlist.where((w) => !w.isAchieved).toList();
    String wishlistSummary;
    if (pendingWish.isEmpty) {
      wishlistSummary = 'Belum ada wishlist aktif';
    } else {
      final w = pendingWish.first;
      final diff = w.price - health.totalSafe;
      wishlistSummary = diff <= 0
          ? 'Wishlist: ${w.title} · Aman dibeli'
          : 'Wishlist: ${w.title} · Kurang ${formatRupiah(diff)}';
    }

    final billsRatio = '${bills.paidCount}/${bills.totalCount} tagihan lunas bulan ini';
    final billsStatusLine = bills.totalCount == 0
        ? 'Ketuk untuk atur daftar tagihan bulanan'
        : bills.unpaidCount == 0
            ? 'Semua tagihan bulan ini sudah dibayar'
            : 'Belum dibayar: ${bills.unpaidItems.take(3).map((b) => b.name).join(', ')}${bills.unpaidCount > 3 ? ' +${bills.unpaidCount - 3}' : ''}';

    await HomeWidgetBridge.updateWidget(
      widgetStyle: effectiveWidgetStyle,
      updatedAt: 'Update ${formatTimeHHMM(DateTime.now())}',
      totalBalance: total,
      safeSpendable: safe,
      unpaidInstallment: unpaid,
      installmentMeta: instMeta,
      favNames: favNames,
      favBalances: favBalances,
      instPaidRatio: instRatio,
      savingsWalletLabel: 'Tabungan ${sm.savingsWalletName}',
      savingsAmount: formatRupiah(sm.accumulated),
      nextDueLabel: nextDue,
      monthIncome: formatRupiah(health.monthIncome),
      monthExpense: formatRupiah(health.monthExpense),
      wishlistSummary: wishlistSummary,
      billsRatio: billsRatio,
      billsPaidAmount: formatRupiah(bills.paidAmountThisMonth),
      billsUnpaidEstimate: formatRupiah(bills.unpaidEstimateThisMonth),
      billsStatusLine: billsStatusLine,
      hideBalance: state.hideBalance,
    );
  }

  // ==========================================================
  // WALLET HELPERS & METRICS
  // ==========================================================
  ThemeMode get themeMode => state.theme == 'dark' ? ThemeMode.dark : ThemeMode.light;

  String displayMoney(num amount) => state.hideBalance ? 'Rp ••••••' : formatRupiah(amount);

  WalletMeta getWalletMeta(String? id) {
    if (id == null || id.isEmpty) return kWalletCatalogMap['cash']!;
    if (kWalletCatalogMap.containsKey(id)) return kWalletCatalogMap[id]!;
    if (state.customWallets.containsKey(id)) return state.customWallets[id]!;
    final clean = id.replaceFirst(RegExp(r'^custom_'), '').toUpperCase();
    final code = clean.length >= 3 ? clean.substring(0, 3) : (clean.isEmpty ? 'DMP' : clean);
    return WalletMeta(
      id: id,
      name: id,
      shortName: id,
      code: code,
      type: 'bank',
      group: 'bank',
      brandBg: '#0F4C5C',
      brandText: '#FFFFFF',
      badge: 'Dompet',
      desc: 'Dompet tersimpan.',
    );
  }

  List<String> get orderedActiveWalletIds {
    final favs = state.favoriteWallets.where((id) => state.activeWallets.contains(id)).toList();
    final rest = state.activeWallets.where((id) => !favs.contains(id)).toList();
    return [...favs, ...rest];
  }

  List<String> get allHistoricalWalletIds {
    final set = <String>{...orderedActiveWalletIds, ...state.wallets.keys};
    for (final tx in state.transactions) {
      if (tx.wallet != null) set.add(tx.wallet!);
      if (tx.fromWallet != null) set.add(tx.fromWallet!);
      if (tx.toWallet != null) set.add(tx.toWallet!);
    }
    return set.toList();
  }

  int walletBalance(String id) => state.wallets[id] ?? 0;

  String get savingsWalletId {
    if (state.activeWallets.contains(state.savingsWallet)) return state.savingsWallet;
    if (state.activeWallets.contains('seabank')) return 'seabank';
    return state.activeWallets.isNotEmpty ? state.activeWallets.first : 'cash';
  }

  int getTotalAllBalance() {
    final keys = {...state.activeWallets, ...state.wallets.keys};
    var total = 0;
    for (final k in keys) {
      total += state.wallets[k] ?? 0;
    }
    return total;
  }

  /// Cash outside locked savings BEFORE reserving unpaid installments & monthly bills.
  int getTotalGrossSpendable() {
    final sm = getSavingsMetrics();
    final savId = savingsWalletId;
    final keys = {...state.activeWallets, ...state.wallets.keys};
    var total = 0;
    for (final k in keys) {
      total += (k == savId) ? sm.safeToSpend : (state.wallets[k] ?? 0);
    }
    return total;
  }

  /// Unpaid monthly installments + unpaid monthly bills estimate reserved this month.
  int getReservedObligationsThisMonth([DateTime? now]) {
    final instUnpaid = getInstallmentSummary(now).unpaidAmount;
    final billsUnpaid = getMonthlyBillsSummary(now).unpaidEstimateThisMonth;
    return instUnpaid + billsUnpaid;
  }

  /// True spendable cash: deducts locked savings AND unpaid monthly installments + fixed bills.
  /// Self-reconciling: paying an installment/bill lowers wallet balance AND clears its reservation.
  int getTotalSafeSpendable([DateTime? now]) {
    return getTotalGrossSpendable() - getReservedObligationsThisMonth(now);
  }

  MonthlyBillsSummary getMonthlyBillsSummary([DateTime? now]) {
    final ref = now ?? DateTime.now();
    final curKey = getMonthKey(ref);
    final unpaidItems = <MonthlyBillItem>[];
    final paidItems = <({MonthlyBillItem bill, MonthlyBillPayment payment})>[];
    var paidAmount = 0;
    var unpaidEstimate = 0;

    for (final bill in state.monthlyBills) {
      final paid = bill.paymentForMonth(curKey);
      if (paid != null) {
        paidItems.add((bill: bill, payment: paid));
        paidAmount += paid.amount;
      } else {
        unpaidItems.add(bill);
        unpaidEstimate += bill.effectiveEstimate;
      }
    }

    return MonthlyBillsSummary(
      monthKey: curKey,
      totalCount: state.monthlyBills.length,
      paidCount: paidItems.length,
      unpaidCount: unpaidItems.length,
      paidAmountThisMonth: paidAmount,
      unpaidEstimateThisMonth: unpaidEstimate,
      unpaidItems: unpaidItems,
      paidItems: paidItems,
    );
  }

  Future<void> syncDueReminders([DateTime? now]) async {
    final ref = now ?? DateTime.now();
    final reminders = <Map<String, dynamic>>[];

    void scheduleForItem({
      required int baseId,
      required String title,
      required int amount,
      required int dueDay,
      required String kind,
    }) {
      final maxDay = daysInMonth(ref.year, ref.month);
      final clampedDay = dueDay.clamp(1, maxDay);
      final dueDate = DateTime(ref.year, ref.month, clampedDay, 9, 0);
      final h3Date = dueDate.subtract(const Duration(days: 3));
      final amountText = amount > 0 ? ' (${formatRupiah(amount)})' : '';

      if (h3Date.isAfter(ref)) {
        reminders.add({
          'id': baseId * 2,
          'triggerAtMillis': h3Date.millisecondsSinceEpoch,
          'title': 'Pengingat $kind · H-3',
          'body': '$title$amountText jatuh tempo tanggal $clampedDay bulan ini.',
        });
      }
      if (dueDate.isAfter(ref)) {
        reminders.add({
          'id': baseId * 2 + 1,
          'triggerAtMillis': dueDate.millisecondsSinceEpoch,
          'title': 'Jatuh tempo hari ini',
          'body': '$title$amountText belum dibayar bulan ini.',
        });
      }
    }

    for (final it in state.installments) {
      final st = getInstallmentStatus(it, ref);
      if (st.billThisMonth) {
        scheduleForItem(
          baseId: it.id.hashCode.abs() % 400000 + 1000,
          title: it.name,
          amount: it.monthlyAmount,
          dueDay: st.dueDay,
          kind: 'cicilan',
        );
      }
    }

    final curKey = getMonthKey(ref);
    for (final bill in state.monthlyBills) {
      if (bill.dueDay != null && bill.paymentForMonth(curKey) == null) {
        scheduleForItem(
          baseId: bill.id.hashCode.abs() % 400000 + 500000,
          title: bill.name,
          amount: bill.effectiveEstimate,
          dueDay: bill.dueDay!,
          kind: 'tagihan',
        );
      }
    }

    await HomeWidgetBridge.syncDueReminders(reminders);
  }

  SavingsMetrics getSavingsMetrics() {
    final savId = savingsWalletId;
    final savMeta = getWalletMeta(savId);
    final accumulated = state.savings.accumulated < 0 ? 0 : state.savings.accumulated;
    final monthlyTarget = state.savings.monthlyTarget < 0 ? 0 : state.savings.monthlyTarget;
    final sbBalance = state.wallets[savId] ?? 0;
    final totalUsed = state.savings.usedHistory.fold<int>(0, (acc, u) => acc + u.amount);

    final curKey = getMonthKey();
    final curName = monthKeyToLabel(curKey);
    final isFulfilled = state.savings.history.any((h) => h.monthKey == curKey);

    int currentMonthSaved;
    bool isMonthAchieved;
    int totalCommitted;
    int progressPct;

    if (isFulfilled) {
      currentMonthSaved = monthlyTarget;
      isMonthAchieved = true;
      progressPct = 100;
      totalCommitted = accumulated;
    } else {
      final avail = (sbBalance - accumulated).clamp(0, 1 << 60);
      currentMonthSaved = avail < monthlyTarget ? avail : monthlyTarget;
      isMonthAchieved = monthlyTarget > 0 && avail >= monthlyTarget;
      progressPct = monthlyTarget > 0 ? ((avail / monthlyTarget) * 100).round().clamp(0, 100) : 100;
      totalCommitted = accumulated + monthlyTarget;
    }

    final safeToSpend = (sbBalance - totalCommitted).clamp(0, 1 << 60);
    final encroached = sbBalance < totalCommitted ? (totalCommitted - sbBalance) : 0;

    return SavingsMetrics(
      savingsWalletId: savId,
      savingsWalletName: savMeta.name,
      accumulated: accumulated,
      monthlyTarget: monthlyTarget,
      sbBalance: sbBalance,
      totalUsed: totalUsed,
      usedHistory: state.savings.usedHistory,
      currentMonthSaved: currentMonthSaved,
      isCurrentMonthFulfilled: isFulfilled,
      isMonthTargetAchieved: isMonthAchieved,
      totalCommitted: totalCommitted,
      safeToSpend: safeToSpend,
      encroachedAmount: encroached,
      isBelowTarget: totalCommitted > 0 && sbBalance < totalCommitted,
      isAtLimit: totalCommitted > 0 && sbBalance == totalCommitted,
      progressPct: progressPct,
      currentMonthKey: curKey,
      currentMonthName: curName,
    );
  }

  // ==========================================================
  // INSTALLMENT METRICS & BREAKDOWN
  // ==========================================================
  InstallmentStatus getInstallmentStatus(InstallmentItem it, [DateTime? now]) {
    final ref = now ?? DateTime.now();
    final curKey = getMonthKey(ref);
    final tenor = it.tenor;
    final isOpenEnded = tenor <= 0;
    final paidCount = it.initialPaid + it.payments.length;
    final isFinished = !isOpenEnded && paidCount >= tenor;
    final remainingCount = isOpenEnded ? null : (tenor - paidCount).clamp(0, 9999);
    final remainingDebt = isOpenEnded ? null : remainingCount! * it.monthlyAmount;
    InstallmentPayment? paidThisMonth;
    for (final p in it.payments) {
      if (p.monthKey == curKey) {
        paidThisMonth = p;
        break;
      }
    }
    final notStartedYet = it.startMonth.isNotEmpty && it.startMonth.compareTo(curKey) > 0;
    final maxDay = daysInMonth(ref.year, ref.month);
    final dueDay = it.dueDay.clamp(1, maxDay);
    final daysToDue = dueDay - ref.day;
    final billThisMonth = !isFinished && !notStartedYet && paidThisMonth == null;

    var status = 'upcoming';
    if (isFinished) {
      status = 'finished';
    } else if (paidThisMonth != null) {
      status = 'paid';
    } else if (notStartedYet) {
      status = 'not_started';
    } else if (daysToDue < 0) {
      status = 'overdue';
    } else if (daysToDue == 0) {
      status = 'today';
    } else if (daysToDue <= 3) {
      status = 'soon';
    }

    String? payoffKey;
    if (!isOpenEnded && !isFinished && (remainingCount ?? 0) > 0) {
      final base = notStartedYet
          ? it.startMonth
          : (paidThisMonth != null ? addMonthsToKey(curKey, 1) : curKey);
      payoffKey = addMonthsToKey(base, remainingCount! - 1);
    }
    final progressPct = isOpenEnded ? 0 : ((paidCount / tenor) * 100).round().clamp(0, 100);

    return InstallmentStatus(
      curKey: curKey,
      tenor: tenor,
      isOpenEnded: isOpenEnded,
      paidCount: paidCount,
      isFinished: isFinished,
      remainingCount: remainingCount,
      remainingDebt: remainingDebt,
      paidThisMonth: paidThisMonth,
      notStartedYet: notStartedYet,
      dueDay: dueDay,
      daysToDue: daysToDue,
      billThisMonth: billThisMonth,
      status: status,
      payoffKey: payoffKey,
      progressPct: progressPct,
    );
  }

  int _monthlyIncomeReference() {
    final curKey = getMonthKey();
    final lastKey = addMonthsToKey(curKey, -1);
    var thisMonth = 0;
    var lastMonth = 0;
    for (final tx in state.transactions) {
      if (tx.type != 'income' && !(tx.type == 'topup' && tx.incomeSubType == 'utama')) continue;
      final d = DateTime.tryParse(tx.date);
      if (d == null) continue;
      final k = getMonthKey(d.toLocal());
      if (k == curKey) thisMonth += tx.amount;
      if (k == lastKey) lastMonth += tx.amount;
    }
    return thisMonth > 0 ? thisMonth : lastMonth;
  }

  InstallmentSummary getInstallmentSummary([DateTime? now]) {
    var totalThisMonth = 0;
    var paidAmount = 0;
    var unpaidAmount = 0;
    var billCount = 0;
    var paidCount = 0;
    var unpaidCount = 0;
    var overdueCount = 0;
    var dueSoonCount = 0;
    var activeCount = 0;
    var finishedCount = 0;
    var totalMonthlyCommitment = 0;
    var totalRemainingDebt = 0;
    InstallmentWithStatus? nextDue;

    for (final it in state.installments) {
      final s = getInstallmentStatus(it, now);
      if (s.isFinished) {
        finishedCount++;
      } else {
        activeCount++;
        totalMonthlyCommitment += it.monthlyAmount;
        if (s.remainingDebt != null) totalRemainingDebt += s.remainingDebt!;
      }
      if (s.paidThisMonth != null) {
        totalThisMonth += s.paidThisMonth!.amount;
        paidAmount += s.paidThisMonth!.amount;
        billCount++;
        paidCount++;
      } else if (s.billThisMonth) {
        totalThisMonth += it.monthlyAmount;
        unpaidAmount += it.monthlyAmount;
        billCount++;
        unpaidCount++;
        if (s.status == 'overdue') overdueCount++;
        if (s.status == 'today' || s.status == 'soon') dueSoonCount++;
        if (nextDue == null || s.daysToDue < nextDue.status.daysToDue) {
          nextDue = InstallmentWithStatus(it, s);
        }
      }
    }

    final inc = _monthlyIncomeReference();
    final ratioPct = inc > 0 ? ((totalMonthlyCommitment / inc) * 100).round() : null;

    return InstallmentSummary(
      totalThisMonth: totalThisMonth,
      paidAmount: paidAmount,
      unpaidAmount: unpaidAmount,
      billCount: billCount,
      paidCount: paidCount,
      unpaidCount: unpaidCount,
      overdueCount: overdueCount,
      dueSoonCount: dueSoonCount,
      activeCount: activeCount,
      finishedCount: finishedCount,
      totalMonthlyCommitment: totalMonthlyCommitment,
      totalRemainingDebt: totalRemainingDebt,
      nextDue: nextDue,
      ratioPct: ratioPct,
    );
  }

  List<InstallmentCategorySummary> getInstallmentCategoryBreakdown() {
    final map = <String, InstallmentCategorySummary>{
      for (final t in kInstallmentTypes) t.id: InstallmentCategorySummary(t),
    };
    for (final it in state.installments) {
      final key = map.containsKey(it.type) ? it.type : 'lainnya';
      final cat = map[key]!;
      final s = getInstallmentStatus(it);
      cat.totalCount++;
      if (!s.isFinished) {
        cat.activeCount++;
        if (s.isOpenEnded) {
          cat.hasOpenEndedRemaining = true;
        } else {
          cat.totalRemainingDebt += s.remainingDebt ?? 0;
          cat.totalRemainingCount += s.remainingCount ?? 0;
        }
      }
      if (s.paidThisMonth != null) {
        cat.totalThisMonth += s.paidThisMonth!.amount;
        cat.paidThisMonth += s.paidThisMonth!.amount;
        cat.billCount++;
        cat.paidCount++;
      } else if (s.billThisMonth) {
        cat.totalThisMonth += it.monthlyAmount;
        cat.unpaidThisMonth += it.monthlyAmount;
        cat.billCount++;
        cat.unpaidCount++;
        cat.unpaidItems.add(InstallmentWithStatus(it, s));
      }
    }
    return map.values.where((c) => c.activeCount > 0 || c.paidCount > 0).toList();
  }

  FinancialHealth evaluateFinancialHealth() {
    final sm = getSavingsMetrics();
    final now = DateTime.now();
    var monthIncome = 0;
    var monthExpense = 0;
    final catTotals = <String, int>{
      for (final c in kExpenseCategories) c.id: 0,
    };

    for (final tx in state.transactions) {
      final d = DateTime.tryParse(tx.date)?.toLocal();
      if (d == null) continue;
      if (d.month == now.month && d.year == now.year) {
        if (tx.type == 'income' || tx.type == 'topup') {
          monthIncome += tx.amount;
        } else if (tx.type == 'expense') {
          monthExpense += tx.amount;
          final c = tx.category ?? 'lainnya';
          catTotals[c] = (catTotals[c] ?? 0) + tx.amount;
        }
      }
    }

    String? topKey;
    var topVal = 0;
    catTotals.forEach((k, v) {
      if (v > topVal) {
        topVal = v;
        topKey = k;
      }
    });

    final totalSafe = getTotalSafeSpendable();
    final grossSpendable = getTotalGrossSpendable();
    final inst = getInstallmentSummary();
    final bills = getMonthlyBillsSummary();
    final totalReserved = inst.unpaidAmount + bills.unpaidEstimateThisMonth;
    var level = 'safe';
    String msg;

    if (inst.overdueCount > 0) {
      level = 'danger';
      msg = 'Ada ${inst.overdueCount} cicilan telat bayar (${formatRupiah(inst.unpaidAmount)} belum dibayar bulan ini).';
    } else if (totalReserved > 0 && totalReserved > grossSpendable) {
      level = 'danger';
      msg = 'Saldo siap pakai sebelum tagihan (${formatRupiah(grossSpendable)}) kurang ${formatRupiah(totalReserved - grossSpendable)} untuk cicilan & tagihan bulan ini.';
    } else if (sm.isBelowTarget) {
      level = 'danger';
      msg = 'Tabungan di ${sm.savingsWalletName} terpakai ${formatRupiah(sm.encroachedAmount)}. Rem pengeluaran atau catat Tabungan Terpakai.';
    } else if (inst.dueSoonCount > 0 && inst.nextDue != null) {
      level = 'warning';
      final nd = inst.nextDue!;
      msg = 'Cicilan "${nd.item.name}" ${nd.status.daysToDue == 0 ? 'jatuh tempo hari ini' : 'jatuh tempo ${nd.status.daysToDue} hari lagi'} (${formatRupiah(nd.item.monthlyAmount)}).';
    } else if (inst.ratioPct != null && inst.ratioPct! > 30) {
      level = 'warning';
      msg = 'Rasio cicilan ${inst.ratioPct}% dari pemasukan (di atas batas sehat 30%).';
    } else if (monthIncome > 0 && monthExpense > monthIncome * 0.75) {
      level = 'warning';
      msg = 'Pengeluaran bulan ini sudah ${((monthExpense / monthIncome) * 100).round()}% dari pemasukan (${formatRupiah(monthExpense)}).';
    } else {
      final topInfo = topKey != null ? ' Terbesar: ${getExpenseCategory(topKey).label} (${formatRupiah(topVal)}).' : '';
      msg = 'Tabungan aman. Dana siap pakai bersih: ${formatRupiah(totalSafe)}.$topInfo';
    }

    return FinancialHealth(
      sm: sm,
      inst: inst,
      monthIncome: monthIncome,
      monthExpense: monthExpense,
      categoryTotals: catTotals,
      topCategoryKey: topKey,
      topCategoryVal: topVal,
      totalSafe: totalSafe,
      statusLevel: level,
      message: msg,
    );
  }

  // ==========================================================
  // THEME & VISIBILITY
  // ==========================================================
  void setTheme(String themeId) {
    const valid = ['light', 'dark', 'soft_gradient', 'modern_glass'];
    if (!valid.contains(themeId)) return;
    state.theme = themeId;
    widgetStyle = 'auto';
    _prefs?.setString(_kWidgetStyleStorage, 'auto');
    _persistState();
    notifyListeners();
  }

  void toggleTheme() {
    const order = ['light', 'dark', 'soft_gradient', 'modern_glass'];
    final idx = order.indexOf(state.theme);
    state.theme = order[(idx + 1) % order.length];
    widgetStyle = 'auto';
    _prefs?.setString(_kWidgetStyleStorage, 'auto');
    _persistState();
    notifyListeners();
  }

  void toggleHideBalance() {
    state.hideBalance = !state.hideBalance;
    _persistState();
    notifyListeners();
  }

  // ==========================================================
  // WALLETS MANAGEMENT
  // ==========================================================
  String? toggleWalletActive(String walletId) {
    if (state.activeWallets.contains(walletId)) {
      if (state.activeWallets.length <= 1) {
        return 'Minimal harus ada 1 dompet aktif.';
      }
      if (walletBalance(walletId) > 0) {
        return 'Kosongkan saldo ${getWalletMeta(walletId).name} dulu sebelum menonaktifkan.';
      }
      state.activeWallets.remove(walletId);
      state.favoriteWallets.remove(walletId);
      if (state.favoriteWallets.isEmpty) {
        state.favoriteWallets.add(state.activeWallets.first);
      }
      if (state.savingsWallet == walletId) {
        state.savingsWallet = state.activeWallets.first;
      }
      _persistState();
      notifyListeners();
      return null;
    } else {
      state.activeWallets.add(walletId);
      state.wallets.putIfAbsent(walletId, () => 0);
      if (state.favoriteWallets.length < kMaxFavoriteWallets) {
        state.favoriteWallets.add(walletId);
      }
      _persistState();
      notifyListeners();
      return null;
    }
  }

  String? toggleFavoriteWallet(String walletId) {
    if (state.favoriteWallets.contains(walletId)) {
      if (state.favoriteWallets.length <= 1) {
        return 'Minimal 1 dompet favorit harus tampil di beranda.';
      }
      state.favoriteWallets.remove(walletId);
    } else {
      if (state.favoriteWallets.length >= kMaxFavoriteWallets) {
        return 'Maksimal $kMaxFavoriteWallets dompet favorit di beranda. Lepas salah satu dulu.';
      }
      state.favoriteWallets.add(walletId);
    }
    _persistState();
    notifyListeners();
    return null;
  }

  String? addCustomWallet({required String name, required String type}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Nama dompet wajib diisi.';
    final id = 'custom_${DateTime.now().millisecondsSinceEpoch}';
    final letters = trimmed.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toUpperCase();
    final code = letters.length >= 3 ? letters.substring(0, 3) : (letters.isEmpty ? 'DMP' : letters);
    final bg = type == 'ewallet' ? '#007C9C' : (type == 'cash' ? '#0B6E4F' : '#0F4C5C');
    final badge = type == 'ewallet' ? 'E-Wallet' : (type == 'cash' ? 'Tunai' : 'Bank');
    state.customWallets[id] = WalletMeta(
      id: id,
      name: trimmed,
      shortName: trimmed.length > 14 ? trimmed.substring(0, 14) : trimmed,
      code: code,
      type: type,
      group: type == 'ewallet' ? 'ewallet' : 'bank',
      brandBg: bg,
      brandText: '#FFFFFF',
      badge: badge,
      desc: 'Dompet custom ($trimmed).',
    );
    state.activeWallets.add(id);
    state.wallets[id] = 0;
    if (state.favoriteWallets.length < kMaxFavoriteWallets) {
      state.favoriteWallets.add(id);
    }
    _persistState();
    notifyListeners();
    return null;
  }

  // ==========================================================
  // SAVINGS ACTIONS
  // ==========================================================
  void updateSavingsConfig({required String walletId, required int monthlyTarget}) {
    if (state.activeWallets.contains(walletId)) {
      state.savingsWallet = walletId;
    }
    state.savings.monthlyTarget = monthlyTarget < 0 ? 0 : monthlyTarget;
    state.seabankTarget = state.savings.monthlyTarget;
    _persistState();
    notifyListeners();
  }

  String? lockCurrentMonthSavings() {
    final sm = getSavingsMetrics();
    if (sm.isCurrentMonthFulfilled) return 'Tabungan ${sm.currentMonthName} sudah dikunci.';
    if (!sm.isMonthTargetAchieved) {
      return 'Saldo bebas di ${sm.savingsWalletName} belum cukup mencapai target ${formatRupiah(sm.monthlyTarget)}.';
    }
    state.savings.accumulated += sm.monthlyTarget;
    state.savings.history.insert(
      0,
      SavingsHistoryEntry(
        id: 'hist_${DateTime.now().millisecondsSinceEpoch}',
        monthKey: sm.currentMonthKey,
        monthName: sm.currentMonthName,
        amount: sm.monthlyTarget,
        achievedAt: DateTime.now().toIso8601String(),
      ),
    );
    _persistState();
    notifyListeners();
    return null;
  }

  String? useCurrentSavings({
    required int amount,
    required String reason,
    required String mode, // unlock_only | deduct_wallet
  }) {
    final sm = getSavingsMetrics();
    if (amount <= 0) return 'Nominal harus lebih dari Rp 0.';
    if (amount > sm.accumulated) {
      return 'Nominal melebihi Tabungan Saat Ini (${formatRupiah(sm.accumulated)}).';
    }
    String? linkedTxId;
    if (mode == 'deduct_wallet') {
      final bal = walletBalance(sm.savingsWalletId);
      if (bal < amount) {
        return 'Saldo ${sm.savingsWalletName} (${formatRupiah(bal)}) tidak cukup.';
      }
      linkedTxId = _nextId('tx');
      state.wallets[sm.savingsWalletId] = bal - amount;
      state.transactions.insert(
        0,
        WalletTransaction(
          id: linkedTxId,
          type: 'expense',
          wallet: sm.savingsWalletId,
          category: 'lainnya',
          amount: amount,
          note: 'Tabungan Saat Ini Terpakai: ${reason.isEmpty ? 'Keperluan mendesak' : reason}',
          date: DateTime.now().toIso8601String(),
        ),
      );
      _sortTransactions();
    }
    state.savings.accumulated = (state.savings.accumulated - amount).clamp(0, 1 << 60);
    state.savings.usedHistory.insert(
      0,
      SavingsUsedEntry(
        id: 'used_${DateTime.now().millisecondsSinceEpoch}',
        amount: amount,
        reason: reason.isEmpty ? 'Keperluan mendesak' : reason,
        mode: mode,
        txId: linkedTxId,
        walletId: sm.savingsWalletId,
        date: DateTime.now().toIso8601String(),
      ),
    );
    _persistState();
    notifyListeners();
    return null;
  }

  void clearCurrentSavingsAsUsed() {
    final sm = getSavingsMetrics();
    if (sm.accumulated > 0) {
      state.savings.usedHistory.insert(
        0,
        SavingsUsedEntry(
          id: 'used_${DateTime.now().millisecondsSinceEpoch}',
          amount: sm.accumulated,
          reason: 'Tabungan saat ini terpakai (dihapus penuh)',
          mode: 'unlock_only',
          txId: null,
          walletId: sm.savingsWalletId,
          date: DateTime.now().toIso8601String(),
        ),
      );
    }
    state.savings.accumulated = 0;
    state.savings.history.clear();
    _persistState();
    notifyListeners();
  }

  void deleteSavingsHistoryItem(String histId) {
    final idx = state.savings.history.indexWhere((h) => h.id == histId);
    if (idx == -1) return;
    final removed = state.savings.history.removeAt(idx);
    final deducted = removed.amount < state.savings.accumulated ? removed.amount : state.savings.accumulated;
    state.savings.accumulated = (state.savings.accumulated - deducted).clamp(0, 1 << 60);
    if (deducted > 0) {
      state.savings.usedHistory.insert(
        0,
        SavingsUsedEntry(
          id: 'used_${DateTime.now().millisecondsSinceEpoch}',
          amount: deducted,
          reason: 'Tabungan ${removed.monthName} terpakai / dihapus',
          mode: 'unlock_only',
          txId: null,
          walletId: savingsWalletId,
          date: DateTime.now().toIso8601String(),
        ),
      );
    }
    _persistState();
    notifyListeners();
  }

  void undoUsedSavingsItem(String usedId) {
    final idx = state.savings.usedHistory.indexWhere((u) => u.id == usedId);
    if (idx == -1) return;
    final u = state.savings.usedHistory.removeAt(idx);
    state.savings.accumulated += u.amount;
    if (u.txId != null) {
      final txIdx = state.transactions.indexWhere((t) => t.id == u.txId);
      if (txIdx != -1) {
        final tx = state.transactions.removeAt(txIdx);
        if (tx.wallet != null) {
          state.wallets[tx.wallet!] = walletBalance(tx.wallet!) + tx.amount;
        }
      }
    }
    _persistState();
    notifyListeners();
  }

  // ==========================================================
  // TRANSACTIONS (EXPENSE, INCOME, TOPUP, TRANSFER, EDIT, DELETE)
  // ==========================================================
  void _sortTransactions() {
    state.transactions.sort((a, b) => b.date.compareTo(a.date));
  }

  String? addExpense({
    required String wallet,
    required int amount,
    required String category,
    required String note,
    DateTime? date,
  }) {
    if (amount <= 0) return 'Nominal pengeluaran wajib diisi.';
    final bal = walletBalance(wallet);
    if (bal < amount) {
      return 'Saldo ${getWalletMeta(wallet).name} (${formatRupiah(bal)}) tidak mencukupi.';
    }
    state.wallets[wallet] = bal - amount;
    state.transactions.insert(
      0,
      WalletTransaction(
        id: _nextId('tx'),
        type: 'expense',
        wallet: wallet,
        category: category,
        amount: amount,
        note: note.trim().isEmpty ? getExpenseCategory(category).label : note.trim(),
        date: (date ?? DateTime.now()).toIso8601String(),
      ),
    );
    _sortTransactions();
    _persistState();
    notifyListeners();
    return null;
  }

  String? addIncome({
    required String wallet,
    required int amount,
    required String incomeSubType, // gaji | pasif
    required String note,
    bool enableSplit = false,
    String? splitTarget1,
    int splitAmount1 = 0,
    String? splitTarget2,
    int splitAmount2 = 0,
    DateTime? date,
  }) {
    if (amount <= 0) return 'Nominal pemasukan wajib diisi.';
    final a1 = (enableSplit && splitTarget1 != null && splitTarget1 != wallet) ? splitAmount1 : 0;
    final a2 = (enableSplit && splitTarget2 != null && splitTarget2 != wallet) ? splitAmount2 : 0;
    if (enableSplit && a1 + a2 > amount) {
      return 'Pembagian gaji melebihi total pemasukan.';
    }
    final iso = (date ?? DateTime.now()).toIso8601String();
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    state.wallets[wallet] = walletBalance(wallet) + amount;
    state.transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_$nowMs',
        type: 'income',
        incomeSubType: incomeSubType,
        wallet: wallet,
        amount: amount,
        note: note.trim().isEmpty
            ? '${incomeSubType == 'gaji' ? 'Gaji' : 'Tambahan'} ke ${getWalletMeta(wallet).name}'
            : note.trim(),
        date: iso,
      ),
    );

    if (a1 > 0 && splitTarget1 != null) {
      state.wallets[wallet] = walletBalance(wallet) - a1;
      state.wallets[splitTarget1] = walletBalance(splitTarget1) + a1;
      state.transactions.insert(
        0,
        WalletTransaction(
          id: 'tx_${nowMs + 1}',
          type: 'transfer',
          fromWallet: wallet,
          toWallet: splitTarget1,
          amount: a1,
          note: 'Bagi Gaji ke ${getWalletMeta(splitTarget1).name}',
          date: iso,
        ),
      );
    }
    if (a2 > 0 && splitTarget2 != null) {
      state.wallets[wallet] = walletBalance(wallet) - a2;
      state.wallets[splitTarget2] = walletBalance(splitTarget2) + a2;
      state.transactions.insert(
        0,
        WalletTransaction(
          id: 'tx_${nowMs + 2}',
          type: 'transfer',
          fromWallet: wallet,
          toWallet: splitTarget2,
          amount: a2,
          note: 'Bagi Gaji ke ${getWalletMeta(splitTarget2).name}',
          date: iso,
        ),
      );
    }

    _sortTransactions();
    _persistState();
    notifyListeners();
    return null;
  }

  String? addTopup({
    required String wallet,
    required int amount,
    required String incomeSubType, // utama | pasif
    required String note,
  }) {
    if (amount <= 0) return 'Masukkan nominal saldo yang valid.';
    final label = getIncomeSubTypeLabel(incomeSubType);
    state.wallets[wallet] = walletBalance(wallet) + amount;
    state.transactions.insert(
      0,
      WalletTransaction(
        id: _nextId('tx'),
        type: 'topup',
        incomeSubType: incomeSubType,
        wallet: wallet,
        amount: amount,
        note: note.trim().isEmpty
            ? 'Tambah Saldo ${getWalletMeta(wallet).name}${label.isEmpty ? '' : ' ($label)'}'
            : note.trim(),
        date: DateTime.now().toIso8601String(),
      ),
    );
    _sortTransactions();
    _persistState();
    notifyListeners();
    return null;
  }

  String? addTransfer({
    required String fromWallet,
    required String toWallet,
    required int amount,
    required String note,
  }) {
    if (fromWallet == toWallet) return 'Dompet asal dan tujuan tidak boleh sama.';
    if (amount <= 0) return 'Nominal transfer wajib diisi.';
    final bal = walletBalance(fromWallet);
    if (bal < amount) {
      return 'Saldo ${getWalletMeta(fromWallet).name} (${formatRupiah(bal)}) tidak mencukupi.';
    }
    state.wallets[fromWallet] = bal - amount;
    state.wallets[toWallet] = walletBalance(toWallet) + amount;
    state.transactions.insert(
      0,
      WalletTransaction(
        id: _nextId('tx'),
        type: 'transfer',
        fromWallet: fromWallet,
        toWallet: toWallet,
        amount: amount,
        note: note.trim().isEmpty
            ? 'Pindah dari ${getWalletMeta(fromWallet).name} ke ${getWalletMeta(toWallet).name}'
            : note.trim(),
        date: DateTime.now().toIso8601String(),
      ),
    );
    _sortTransactions();
    _persistState();
    notifyListeners();
    return null;
  }

  String? editTransaction({
    required String txId,
    required int newAmount,
    required String note,
    required DateTime date,
    String? wallet,
    String? fromWallet,
    String? toWallet,
    String? category,
    String? incomeSubType,
  }) {
    final idx = state.transactions.indexWhere((t) => t.id == txId);
    if (idx == -1) return 'Transaksi tidak ditemukan.';
    if (newAmount <= 0) return 'Nominal harus lebih dari Rp 0.';
    final tx = state.transactions[idx];

    final deltas = <String, int>{};
    void addDelta(String? wid, int d) {
      if (wid == null || wid.isEmpty || d == 0) return;
      deltas[wid] = (deltas[wid] ?? 0) + d;
    }

    // Revert old impact and apply new impact via net signed delta (no intermediate clamping)
    if (tx.type == 'transfer') {
      final nf = fromWallet ?? tx.fromWallet!;
      final nt = toWallet ?? tx.toWallet!;
      if (nf == nt) return 'Dompet asal dan tujuan tidak boleh sama.';
      addDelta(tx.fromWallet, tx.amount);
      addDelta(tx.toWallet, -tx.amount);
      addDelta(nf, -newAmount);
      addDelta(nt, newAmount);
      tx.fromWallet = nf;
      tx.toWallet = nt;
    } else {
      final nw = wallet ?? tx.wallet!;
      if (tx.type == 'expense') {
        addDelta(tx.wallet, tx.amount);
        addDelta(nw, -newAmount);
        if (category != null) tx.category = category;
      } else {
        addDelta(tx.wallet, -tx.amount);
        addDelta(nw, newAmount);
        if (incomeSubType != null) tx.incomeSubType = incomeSubType;
      }
      tx.wallet = nw;
    }

    deltas.forEach((wid, d) {
      if (d != 0) {
        state.wallets[wid] = (walletBalance(wid) + d).clamp(0, 1 << 60);
      }
    });

    tx.amount = newAmount;
    tx.date = date.toIso8601String();
    if (note.trim().isNotEmpty) tx.note = note.trim();

    if (tx.installmentId != null) {
      for (final inst in state.installments) {
        if (inst.id == tx.installmentId) {
          for (final p in inst.payments) {
            if (p.txId == tx.id) {
              p.amount = tx.amount;
              if (tx.wallet != null) p.wallet = tx.wallet!;
              p.date = tx.date;
            }
          }
        }
      }
    }

    _sortTransactions();
    _persistState();
    notifyListeners();
    return null;
  }

  void deleteTransaction(String txId) {
    final idx = state.transactions.indexWhere((t) => t.id == txId);
    if (idx == -1) return;
    final tx = state.transactions.removeAt(idx);
    if (tx.installmentId != null) {
      for (final inst in state.installments) {
        if (inst.id == tx.installmentId) {
          inst.payments.removeWhere((p) => p.txId == tx.id);
        }
      }
    }
    if (tx.monthlyBillId != null) {
      for (final bill in state.monthlyBills) {
        if (bill.id == tx.monthlyBillId) {
          bill.payments.removeWhere((p) => p.txId == tx.id);
        }
      }
    }
    if (tx.type == 'expense' && tx.wallet != null) {
      state.wallets[tx.wallet!] = walletBalance(tx.wallet!) + tx.amount;
    } else if ((tx.type == 'income' || tx.type == 'topup') && tx.wallet != null) {
      state.wallets[tx.wallet!] = (walletBalance(tx.wallet!) - tx.amount).clamp(0, 1 << 60);
    } else if (tx.type == 'transfer' && tx.fromWallet != null && tx.toWallet != null) {
      state.wallets[tx.fromWallet!] = walletBalance(tx.fromWallet!) + tx.amount;
      state.wallets[tx.toWallet!] = (walletBalance(tx.toWallet!) - tx.amount).clamp(0, 1 << 60);
    }
    _persistState();
    notifyListeners();
  }

  // ==========================================================
  // INSTALLMENTS ACTIONS
  // ==========================================================
  void _recordInstallmentPaymentInternal(InstallmentItem it, int amount, String wallet, DateTime payDate) {
    final s = getInstallmentStatus(it);
    final txId = 'tx_${DateTime.now().millisecondsSinceEpoch}_${it.id.hashCode.abs() % 1000}';
    final iso = payDate.toIso8601String();
    final nth = s.paidCount + 1;
    state.wallets[wallet] = walletBalance(wallet) - amount;
    state.transactions.insert(
      0,
      WalletTransaction(
        id: txId,
        type: 'expense',
        wallet: wallet,
        category: 'cicilan',
        amount: amount,
        note: 'Bayar Cicilan: ${it.name} (${s.isOpenEnded ? 'ke-$nth' : '$nth/${s.tenor}'})',
        date: iso,
        installmentId: it.id,
      ),
    );
    it.payments.add(InstallmentPayment(
      monthKey: s.curKey,
      txId: txId,
      amount: amount,
      wallet: wallet,
      date: iso,
    ));
  }

  String? saveInstallment({
    String? editId,
    required String name,
    required String type,
    required int monthlyAmount,
    required int tenor,
    required int initialPaid,
    required int dueDay,
    required String startMonth,
    required String wallet,
    required String notes,
    bool markPaidNow = false,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || monthlyAmount <= 0) return 'Nama dan nominal cicilan wajib diisi.';
    if (tenor > 0 && initialPaid > tenor) return 'Jumlah sudah dibayar melebihi tenor.';

    if (editId != null && editId.isNotEmpty) {
      final idx = state.installments.indexWhere((x) => x.id == editId);
      if (idx != -1) {
        final it = state.installments[idx];
        it.name = trimmed;
        it.type = type;
        it.monthlyAmount = monthlyAmount;
        it.tenor = tenor;
        it.initialPaid = initialPaid;
        it.dueDay = dueDay.clamp(1, 31);
        it.startMonth = startMonth;
        it.wallet = wallet;
        it.notes = notes.trim();
      }
    } else {
      final curKey = getMonthKey();
      if (markPaidNow) {
        if (startMonth.compareTo(curKey) > 0) {
          return 'Cicilan belum mulai bulan ini, hapus centang "Sudah bayar bulan ini".';
        }
        if (tenor > 0 && initialPaid >= tenor) {
          return 'Cicilan sudah mencapai tenor penuh.';
        }
        final bal = walletBalance(wallet);
        if (bal < monthlyAmount) {
          return 'Saldo ${getWalletMeta(wallet).name} (${formatRupiah(bal)}) tidak cukup untuk memotong ${formatRupiah(monthlyAmount)}.';
        }
      }
      final newItem = InstallmentItem(
        id: 'inst_${DateTime.now().millisecondsSinceEpoch}',
        name: trimmed,
        monthlyAmount: monthlyAmount,
        tenor: tenor,
        initialPaid: initialPaid,
        dueDay: dueDay.clamp(1, 31),
        startMonth: startMonth,
        notes: notes.trim(),
        type: type,
        wallet: wallet,
        payments: [],
        createdAt: DateTime.now().toIso8601String(),
      );
      state.installments.add(newItem);
      if (markPaidNow) {
        _recordInstallmentPaymentInternal(newItem, monthlyAmount, wallet, DateTime.now());
        _sortTransactions();
      }
    }

    _persistState();
    notifyListeners();
    return null;
  }

  String? payInstallment({
    required String installmentId,
    int? customAmount,
    String? customWallet,
    DateTime? date,
  }) {
    final idx = state.installments.indexWhere((x) => x.id == installmentId);
    if (idx == -1) return 'Cicilan tidak ditemukan.';
    final it = state.installments[idx];
    final s = getInstallmentStatus(it);
    if (!s.billThisMonth) return 'Cicilan ini sudah dibayar bulan ini.';

    final amount = customAmount ?? it.monthlyAmount;
    final wallet = customWallet ?? it.wallet;
    if (amount <= 0) return 'Nominal pembayaran tidak valid.';
    final bal = walletBalance(wallet);
    if (bal < amount) {
      return 'Saldo ${getWalletMeta(wallet).name} (${formatRupiah(bal)}) tidak cukup untuk memotong ${formatRupiah(amount)}.';
    }
    _recordInstallmentPaymentInternal(it, amount, wallet, date ?? DateTime.now());
    _sortTransactions();
    _persistState();
    notifyListeners();
    return null;
  }

  ({String? error, int paidCount, int totalDeducted}) payInstallmentCategoryThisMonth(String typeKey) {
    final cat = getInstallmentCategoryBreakdown().where((c) => c.meta.id == typeKey).firstOrNull;
    if (cat == null || cat.unpaidItems.isEmpty) {
      return (error: 'Semua cicilan di kategori ini sudah dibayar bulan ini.', paidCount: 0, totalDeducted: 0);
    }

    final neededByWallet = <String, int>{};
    for (final entry in cat.unpaidItems) {
      final w = entry.item.wallet;
      neededByWallet[w] = (neededByWallet[w] ?? 0) + entry.item.monthlyAmount;
    }
    for (final e in neededByWallet.entries) {
      final bal = walletBalance(e.key);
      if (bal < e.value) {
        return (
          error: 'Saldo ${getWalletMeta(e.key).name} (${formatRupiah(bal)}) tidak cukup untuk total ${formatRupiah(e.value)} di kategori ${cat.meta.label}.',
          paidCount: 0,
          totalDeducted: 0,
        );
      }
    }

    final now = DateTime.now();
    for (final entry in cat.unpaidItems) {
      _recordInstallmentPaymentInternal(entry.item, entry.item.monthlyAmount, entry.item.wallet, now);
    }
    _sortTransactions();
    _persistState();
    notifyListeners();
    return (error: null, paidCount: cat.unpaidItems.length, totalDeducted: cat.unpaidThisMonth);
  }

  int? savingsBreachForCategory(String typeKey) {
    final cat = getInstallmentCategoryBreakdown().where((c) => c.meta.id == typeKey).firstOrNull;
    if (cat == null) return null;
    final savId = savingsWalletId;
    var need = 0;
    for (final entry in cat.unpaidItems) {
      if (entry.item.wallet == savId) need += entry.item.monthlyAmount;
    }
    if (need <= 0) return null;
    final sm = getSavingsMetrics();
    return need > sm.safeToSpend ? (need - sm.safeToSpend) : null;
  }

  void undoInstallmentPaymentThisMonth(String installmentId) {
    final idx = state.installments.indexWhere((x) => x.id == installmentId);
    if (idx == -1) return;
    final it = state.installments[idx];
    final curKey = getMonthKey();
    final pIdx = it.payments.indexWhere((p) => p.monthKey == curKey);
    if (pIdx == -1) return;
    final p = it.payments.removeAt(pIdx);
    final txIdx = state.transactions.indexWhere((t) => t.id == p.txId);
    if (txIdx != -1) {
      final tx = state.transactions.removeAt(txIdx);
      if (tx.wallet != null) {
        state.wallets[tx.wallet!] = walletBalance(tx.wallet!) + tx.amount;
      }
    }
    _persistState();
    notifyListeners();
  }

  void deleteInstallment(String installmentId) {
    state.installments.removeWhere((x) => x.id == installmentId);
    _persistState();
    notifyListeners();
  }

  // ==========================================================
  // MONTHLY RECURRING BILLS ACTIONS (AUTO-RESET PER MONTH)
  // ==========================================================
  String? saveMonthlyBill({
    String? id,
    required String name,
    required int defaultAmount,
    int? dueDay,
    required String iconKey,
    required String wallet,
    required String notes,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Masukkan nama tagihan bulanan.';
    if (defaultAmount < 0) return 'Nominal estimasi tidak valid.';
    final cleanDue = dueDay != null && dueDay > 0 ? dueDay.clamp(1, 31) : null;

    if (id != null) {
      final idx = state.monthlyBills.indexWhere((b) => b.id == id);
      if (idx == -1) return 'Tagihan tidak ditemukan.';
      final b = state.monthlyBills[idx];
      b.name = trimmed;
      b.defaultAmount = defaultAmount;
      b.dueDay = cleanDue;
      b.iconKey = iconKey;
      b.wallet = wallet;
      b.notes = notes.trim();
    } else {
      state.monthlyBills.add(MonthlyBillItem(
        id: _nextId('bill'),
        name: trimmed,
        defaultAmount: defaultAmount,
        dueDay: cleanDue,
        iconKey: iconKey,
        wallet: wallet,
        notes: notes.trim(),
        payments: [],
        createdAt: DateTime.now().toIso8601String(),
      ));
    }
    state.monthlyBillsInitialized = true;
    _persistState();
    notifyListeners();
    return null;
  }

  String? payMonthlyBill({
    required String billId,
    required int amount,
    required String wallet,
    DateTime? date,
    String? note,
  }) {
    final idx = state.monthlyBills.indexWhere((b) => b.id == billId);
    if (idx == -1) return 'Tagihan bulanan tidak ditemukan.';
    if (amount <= 0) return 'Masukkan nominal pembayaran yang valid.';
    final bill = state.monthlyBills[idx];
    final refDate = date ?? DateTime.now();
    final curKey = getMonthKey(refDate);
    if (bill.paymentForMonth(curKey) != null) {
      return 'Tagihan "${bill.name}" sudah dibayar bulan ini.';
    }
    final bal = walletBalance(wallet);
    if (amount > bal) {
      return 'Saldo ${getWalletMeta(wallet).name} (${formatRupiah(bal)}) tidak mencukupi.';
    }

    final txId = _nextId('tx');
    final isoDate = refDate.toIso8601String();
    state.wallets[wallet] = bal - amount;
    bill.wallet = wallet;
    bill.payments.add(MonthlyBillPayment(
      monthKey: curKey,
      txId: txId,
      amount: amount,
      wallet: wallet,
      date: isoDate,
    ));
    state.transactions.insert(
      0,
      WalletTransaction(
        id: txId,
        type: 'expense',
        wallet: wallet,
        category: 'tagihan',
        amount: amount,
        note: (note != null && note.trim().isNotEmpty)
            ? note.trim()
            : 'Tagihan ${bill.name} (${monthKeyToLabel(curKey, short: true)})',
        date: isoDate,
        monthlyBillId: bill.id,
      ),
    );
    _persistState();
    notifyListeners();
    return null;
  }

  void undoMonthlyBillPaymentThisMonth(String billId, [DateTime? now]) {
    final idx = state.monthlyBills.indexWhere((b) => b.id == billId);
    if (idx == -1) return;
    final bill = state.monthlyBills[idx];
    final curKey = getMonthKey(now ?? DateTime.now());
    final pIdx = bill.payments.indexWhere((p) => p.monthKey == curKey);
    if (pIdx == -1) return;
    final p = bill.payments.removeAt(pIdx);
    final txIdx = state.transactions.indexWhere((t) => t.id == p.txId);
    if (txIdx != -1) {
      final tx = state.transactions.removeAt(txIdx);
      if (tx.wallet != null) {
        state.wallets[tx.wallet!] = walletBalance(tx.wallet!) + tx.amount;
      }
    }
    _persistState();
    notifyListeners();
  }

  void deleteMonthlyBill(String billId) {
    state.monthlyBills.removeWhere((b) => b.id == billId);
    state.monthlyBillsInitialized = true;
    _persistState();
    notifyListeners();
  }

  // ==========================================================
  // WISHLIST ACTIONS
  // ==========================================================
  String? saveWishlist({
    String? editId,
    required String title,
    required int price,
    required String category,
    required String notes,
  }) {
    if (title.trim().isEmpty || price <= 0) return 'Nama barang dan harga wajib diisi.';
    if (editId != null && editId.isNotEmpty) {
      final idx = state.wishlist.indexWhere((w) => w.id == editId);
      if (idx != -1) {
        state.wishlist[idx].title = title.trim();
        state.wishlist[idx].price = price;
        state.wishlist[idx].category = category;
        state.wishlist[idx].notes = notes.trim();
      }
    } else {
      state.wishlist.insert(
        0,
        WishlistItem(
          id: 'wl_${DateTime.now().millisecondsSinceEpoch}',
          title: title.trim(),
          price: price,
          category: category,
          notes: notes.trim(),
          isAchieved: false,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    }
    _persistState();
    notifyListeners();
    return null;
  }

  String? achieveWishlist({
    required String wishlistId,
    required bool recordAsExpense,
    String? wallet,
  }) {
    final idx = state.wishlist.indexWhere((w) => w.id == wishlistId);
    if (idx == -1) return 'Wishlist tidak ditemukan.';
    final item = state.wishlist[idx];
    if (recordAsExpense && wallet != null) {
      final bal = walletBalance(wallet);
      if (bal < item.price) {
        return 'Saldo ${getWalletMeta(wallet).name} (${formatRupiah(bal)}) tidak mencukupi.';
      }
      state.wallets[wallet] = bal - item.price;
      state.transactions.insert(
        0,
        WalletTransaction(
          id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
          type: 'expense',
          wallet: wallet,
          category: 'online',
          amount: item.price,
          note: 'Wishlist Tercapai: ${item.title}',
          date: DateTime.now().toIso8601String(),
        ),
      );
      _sortTransactions();
    }
    item.isAchieved = true;
    item.achievedAt = DateTime.now().toIso8601String();
    _persistState();
    notifyListeners();
    return null;
  }

  void deleteWishlist(String id) {
    state.wishlist.removeWhere((w) => w.id == id);
    _persistState();
    notifyListeners();
  }

  // ==========================================================
  // BACKUP JSON, CSV, DEMO & RESET
  // ==========================================================
  String exportStateJson() => jsonEncode(state.toJson());

  String? restoreFromJson(String raw) {
    try {
      final decoded = jsonDecode(raw.trim());
      if (decoded is Map && decoded['wallets'] is Map && decoded['transactions'] is List) {
        state = WalletState.fromJson(Map<String, dynamic>.from(decoded));
        _persistState();
        notifyListeners();
        return null;
      }
      return 'Format JSON tidak valid.';
    } catch (_) {
      return 'Gagal membaca JSON backup.';
    }
  }

  String buildCsvReport() {
    const headers = ['Tanggal', 'Jenis', 'Dompet', 'Kategori', 'Nominal (Rp)', 'Catatan'];
    const jenisMap = {
      'income': 'Pemasukan',
      'expense': 'Pengeluaran',
      'topup': 'Tambah Saldo',
      'transfer': 'Transfer',
    };
    final lines = <String>[headers.join(',')];
    for (final tx in state.transactions) {
      final d = DateTime.tryParse(tx.date)?.toLocal();
      final tgl = d != null ? formatDateInputStr(d) : tx.date;
      final dompet = tx.type == 'transfer'
          ? '${getWalletMeta(tx.fromWallet).name} -> ${getWalletMeta(tx.toWallet).name}'
          : getWalletMeta(tx.wallet).name;
      final kat = tx.type == 'expense'
          ? getExpenseCategory(tx.category).label
          : (getIncomeSubTypeLabel(tx.incomeSubType).isEmpty ? '-' : getIncomeSubTypeLabel(tx.incomeSubType));
      final noteClean = '"${tx.note.replaceAll('"', '""')}"';
      lines.add([tgl, jenisMap[tx.type] ?? tx.type, dompet, kat, tx.amount, noteClean].join(','));
    }
    return lines.join('\n');
  }

  void loadDemoData() {
    final now = DateTime.now();
    String ago(int d) => now.subtract(Duration(days: d)).toIso8601String();
    final curTheme = state.theme;
    state = WalletState.initial()
      ..theme = curTheme
      ..wallets = {'cash': 450000, 'bjb': 650000, 'seabank': 1000000, 'shopeepay': 150000}
      ..wishlist = [
        WishlistItem(
          id: 'wl_1',
          title: 'Sepatu Olahraga Running',
          price: 350000,
          category: 'fashion',
          notes: 'Untuk lari pagi',
          isAchieved: false,
          createdAt: ago(5),
        ),
      ]
      ..installments = [
        InstallmentItem(
          id: 'inst_1',
          name: 'SPayLater Gadget',
          monthlyAmount: 250000,
          tenor: 6,
          initialPaid: 2,
          dueDay: 25,
          startMonth: addMonthsToKey(getMonthKey(), -2),
          notes: 'Cicilan 0%',
          type: 'paylater',
          wallet: 'shopeepay',
          payments: [],
          createdAt: ago(20),
        ),
      ]
      ..transactions = [
        WalletTransaction(id: 'tx_1', type: 'income', incomeSubType: 'gaji', wallet: 'bjb', amount: 2000000, note: 'Gaji Bulanan', date: ago(3)),
        WalletTransaction(id: 'tx_2', type: 'transfer', fromWallet: 'bjb', toWallet: 'seabank', amount: 750000, note: 'Pindah ke SeaBank (Tabungan)', date: ago(2)),
        WalletTransaction(id: 'tx_3', type: 'topup', incomeSubType: 'pasif', wallet: 'seabank', amount: 250000, note: 'Bonus proyek (Pasif)', date: ago(2)),
        WalletTransaction(id: 'tx_4', type: 'expense', wallet: 'cash', category: 'bensin', amount: 50000, note: 'Isi Bensin Motor', date: ago(1)),
        WalletTransaction(id: 'tx_5', type: 'expense', wallet: 'cash', category: 'makan', amount: 100000, note: 'Makan Harian', date: ago(0)),
      ];
    _persistState();
    notifyListeners();
  }

  void resetAllData() {
    for (final k in state.wallets.keys.toList()) {
      state.wallets[k] = 0;
    }
    state.savings = SavingsState(accumulated: 0, monthlyTarget: 500000, history: [], usedHistory: []);
    state.seabankTarget = 500000;
    state.wishlist.clear();
    state.installments.clear();
    state.transactions.clear();
    _persistState();
    notifyListeners();
  }

  // ==========================================================
  // SUPABASE CLOUD AUTO-BACKUP
  // ==========================================================
  void _scheduleAutoBackup() {
    if (supabaseSession == null || !autoBackupEnabled) return;
    _pendingSync = true;
    _autoBackupTimer?.cancel();
    _autoBackupTimer = Timer(const Duration(milliseconds: 2500), () {
      unawaited(pushBackupToCloud(silent: true));
    });
  }

  void setAutoBackupEnabled(bool enabled) {
    autoBackupEnabled = enabled;
    _saveSupabaseMeta();
    notifyListeners();
    if (enabled) _scheduleAutoBackup();
  }

  Future<SupabaseSession?> _ensureFreshSession({bool force = false}) async {
    final cur = supabaseSession;
    if (cur == null) return null;
    final nowSec = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if (!force && cur.expiresAt - nowSec > 90) return cur;
    final refreshed = await SupabaseService.refreshToken(cur);
    if (refreshed != null) {
      _saveSupabaseSession(refreshed);
      notifyListeners();
      return refreshed;
    }
    if (force) {
      _saveSupabaseSession(null);
      notifyListeners();
      return null;
    }
    return cur;
  }

  Future<({String? error, CloudBackupRow? existingCloudToRestore, bool pushedInitial})> signInSupabase(
    String email,
    String password,
  ) async {
    isCloudAuthBusy = true;
    notifyListeners();
    try {
      final res = await SupabaseService.signIn(email.trim(), password);
      if (res.error != null || res.session == null) {
        return (error: res.error ?? 'Gagal masuk.', existingCloudToRestore: null, pushedInitial: false);
      }
      _saveSupabaseSession(res.session);
      notifyListeners();

      final cloud = await SupabaseService.fetchBackup(res.session!);
      final localEmpty = state.transactions.isEmpty && getTotalAllBalance() == 0;
      if (cloud.row != null) {
        lastCloudBackupAt = cloud.row!.updatedAt;
        _saveSupabaseMeta();
        notifyListeners();
        if (localEmpty) {
          return (error: null, existingCloudToRestore: cloud.row, pushedInitial: false);
        }
        return (error: null, existingCloudToRestore: null, pushedInitial: false);
      } else {
        await pushBackupToCloud(silent: true);
        return (error: null, existingCloudToRestore: null, pushedInitial: true);
      }
    } finally {
      isCloudAuthBusy = false;
      notifyListeners();
    }
  }

  Future<({String? error, bool needsConfirmation})> signUpSupabase(String email, String password) async {
    isCloudAuthBusy = true;
    notifyListeners();
    try {
      final res = await SupabaseService.signUp(email.trim(), password);
      if (res.error != null) return (error: res.error, needsConfirmation: false);
      if (res.session != null) {
        _saveSupabaseSession(res.session);
        notifyListeners();
        await pushBackupToCloud(silent: true);
        return (error: null, needsConfirmation: false);
      }
      return (error: null, needsConfirmation: res.needsEmailConfirmation);
    } finally {
      isCloudAuthBusy = false;
      notifyListeners();
    }
  }

  Future<void> signOutSupabase() async {
    final token = supabaseSession?.accessToken;
    _autoBackupTimer?.cancel();
    _pendingSync = false;
    cloudSyncStatus = 'idle';
    _saveSupabaseSession(null);
    notifyListeners();
    if (token != null && token.isNotEmpty) {
      unawaited(SupabaseService.signOut(token));
    }
  }

  Future<String?> pushBackupToCloud({bool silent = false}) async {
    var session = await _ensureFreshSession();
    if (session == null) return 'Masuk ke akun Supabase dulu.';
    if (_syncInFlight) {
      _pendingSync = true;
      return null;
    }

    _syncInFlight = true;
    _pendingSync = false;
    cloudSyncStatus = 'syncing';
    if (!silent) isCloudAuthBusy = true;
    notifyListeners();

    try {
      var res = await SupabaseService.upsertBackup(session, state.toJson());
      if (res.unauthorized) {
        session = await _ensureFreshSession(force: true);
        if (session != null) {
          res = await SupabaseService.upsertBackup(session, state.toJson());
        }
      }
      if (res.ok) {
        lastCloudBackupAt = res.updatedAt ?? DateTime.now().toIso8601String();
        cloudSyncStatus = 'idle';
        _saveSupabaseMeta();
        notifyListeners();
        return null;
      }
      cloudSyncStatus = 'error';
      notifyListeners();
      return res.error ?? 'Gagal backup ke Supabase.';
    } finally {
      _syncInFlight = false;
      if (!silent) isCloudAuthBusy = false;
      notifyListeners();
      if (_pendingSync) {
        _scheduleAutoBackup();
      }
    }
  }

  Future<({CloudBackupRow? row, String? error})> fetchCloudBackup() async {
    var session = await _ensureFreshSession();
    if (session == null) return (row: null, error: 'Masuk ke akun Supabase dulu.');
    isCloudAuthBusy = true;
    notifyListeners();
    try {
      var res = await SupabaseService.fetchBackup(session);
      if (res.unauthorized) {
        session = await _ensureFreshSession(force: true);
        if (session == null) return (row: null, error: 'Sesi berakhir, silakan masuk kembali.');
        res = await SupabaseService.fetchBackup(session);
      }
      if (res.error != null) return (row: null, error: res.error);
      if (res.row == null) return (row: null, error: 'Belum ada cadangan tersimpan di akun ini.');
      return (row: res.row, error: null);
    } finally {
      isCloudAuthBusy = false;
      notifyListeners();
    }
  }

  String? applyCloudBackup(CloudBackupRow row) {
    if (row.payload['wallets'] is! Map || row.payload['transactions'] is! List) {
      return 'Format cadangan cloud tidak valid.';
    }
    state = WalletState.fromJson(row.payload);
    lastCloudBackupAt = row.updatedAt ?? DateTime.now().toIso8601String();
    _saveSupabaseMeta();
    _persistState(skipCloud: true);
    notifyListeners();
    return null;
  }

  // ==========================================================
  // GEMINI AI (PERMANENTLY LOCKED TO gemini-3.8-flash)
  // ==========================================================
  void saveGeminiApiKey(String key) {
    geminiApiKey = key.trim();
    _prefs?.setString(_kGeminiKeyStorage, geminiApiKey);
    notifyListeners();
  }

  AiChatMessage _buildInitialAiGreeting() {
    final totalSafe = getTotalSafeSpendable();
    final sm = getSavingsMetrics();
    final walletLines = orderedActiveWalletIds
        .take(6)
        .map((id) => '- **${getWalletMeta(id).name}**: ${formatRupiah(walletBalance(id))}')
        .join('\n');
    return AiChatMessage(
      role: 'assistant',
      text: 'Halo, aku siap bantu cek kondisi keuanganmu di semua bank dan e-wallet aktif:\n\n'
          '$walletLines\n'
          '- **Dana Siap Pakai**: ${formatRupiah(totalSafe)}\n'
          '- **Tabungan Saat Ini (${sm.savingsWalletName})**: ${formatRupiah(sm.accumulated)}\n\n'
          'Tanya soal alokasi gaji, cicilan, atau wishlist kapan saja.',
      time: DateTime.now().toIso8601String(),
    );
  }

  void setAiReplyTarget(AiChatMessage msg) {
    final clean = msg.role == 'user' ? msg.text : stripAiModelFooter(msg.text);
    activeAiReply = AiReplyQuote(
      role: msg.role,
      text: clean.length > 280 ? clean.substring(0, 280) : clean,
    );
    notifyListeners();
  }

  void clearAiReplyTarget() {
    activeAiReply = null;
    notifyListeners();
  }

  void clearAiChatHistory() {
    activeAiReply = null;
    aiChatHistory = [_buildInitialAiGreeting()];
    _saveAiChat();
    notifyListeners();
  }

  Map<String, dynamic> _buildFinancialSnapshotForAi() {
    final health = evaluateFinancialHealth();
    final sm = health.sm;
    final inst = health.inst;

    final saldoDompet = <String, String>{};
    for (final id in orderedActiveWalletIds) {
      final m = getWalletMeta(id);
      saldoDompet['${m.name} (${m.badge})'] = formatRupiah(walletBalance(id));
    }

    final daftarCicilan = state.installments.map((it) {
      final s = getInstallmentStatus(it);
      return {
        'nama': it.name,
        'nominal_per_bulan': formatRupiah(it.monthlyAmount),
        'jatuh_tempo_tgl': it.dueDay,
        'progres': s.isOpenEnded ? '${s.paidCount}x' : '${s.paidCount}/${s.tenor}x',
        'sisa_utang': s.isOpenEnded ? '-' : formatRupiah(s.remainingDebt ?? 0),
        'dompet': getWalletMeta(it.wallet).name,
        'status': s.status,
      };
    }).toList();

    return {
      'waktuSekarang': formatHeaderDate(DateTime.now()),
      'dompetFavoritBeranda': state.favoriteWallets.map((id) => getWalletMeta(id).name).toList(),
      'saldoSemuaDompet': saldoDompet,
      'totalSemuaDompet': formatRupiah(getTotalAllBalance()),
      'danaSiapPakaiDiLuarTabungan': formatRupiah(health.totalSafe),
      'statusTabungan': {
        'dompetTabungan': sm.savingsWalletName,
        'tabunganSaatIni': formatRupiah(sm.accumulated),
        'tabunganSaatIniTerpakaiTotal': formatRupiah(sm.totalUsed),
        'targetBulanIni': formatRupiah(sm.monthlyTarget),
        'saldoAmanBolehDipakai': formatRupiah(sm.safeToSpend),
      },
      'ringkasanBulanIni': {
        'pemasukan': formatRupiah(health.monthIncome),
        'pengeluaran': formatRupiah(health.monthExpense),
        'statusOtomatis': health.message,
      },
      'ringkasanCicilan': {
        'totalBulanIni': formatRupiah(inst.totalThisMonth),
        'sudahDibayar': formatRupiah(inst.paidAmount),
        'belumDibayar': formatRupiah(inst.unpaidAmount),
        'totalSisaUtang': formatRupiah(inst.totalRemainingDebt),
        'rasioPemasukan': inst.ratioPct == null ? '-' : '${inst.ratioPct}%',
      },
      'daftarCicilan': daftarCicilan,
      'tagihanRutinBulanan': {
        'sudahDibayar': getMonthlyBillsSummary().paidCount,
        'totalItem': getMonthlyBillsSummary().totalCount,
        'nominalSudahDibayar': formatRupiah(getMonthlyBillsSummary().paidAmountThisMonth),
        'estimasiBelumDibayar': formatRupiah(getMonthlyBillsSummary().unpaidEstimateThisMonth),
        'daftar': state.monthlyBills.map((b) {
          final p = b.paymentForMonth(getMonthKey());
          return {
            'nama': b.name,
            'status': p != null ? 'sudah dibayar (${formatRupiah(p.amount)})' : 'belum dibayar (estimasi ${formatRupiah(b.effectiveEstimate)})',
          };
        }).toList(),
      },
      'wishlistBelumTercapai': state.wishlist
          .where((w) => !w.isAchieved)
          .map((w) => {'nama': w.title, 'harga': formatRupiah(w.price)})
          .toList(),
      'riwayat15TransaksiTerakhir': state.transactions.take(15).map((tx) {
        final d = DateTime.tryParse(tx.date)?.toLocal();
        return {
          'tanggal': d != null ? formatDateInputStr(d) : tx.date,
          'jenis': tx.type,
          'dompet': tx.type == 'transfer'
              ? '${getWalletMeta(tx.fromWallet).name} -> ${getWalletMeta(tx.toWallet).name}'
              : getWalletMeta(tx.wallet).name,
          'nominal': formatRupiah(tx.amount),
          'catatan': tx.note.isEmpty ? '-' : tx.note,
        };
      }).toList(),
    };
  }

  Future<void> sendAiMessage(String text, {AiReplyQuote? overrideReply}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || isAiLoading) return;

    final replyContext = overrideReply ?? activeAiReply;
    activeAiReply = null;

    aiChatHistory.add(AiChatMessage(
      role: 'user',
      text: trimmed,
      time: DateTime.now().toIso8601String(),
      replyTo: replyContext,
    ));
    _saveAiChat();
    notifyListeners();

    if (geminiApiKey.isEmpty) {
      final h = evaluateFinancialHealth();
      aiChatHistory.add(AiChatMessage(
        role: 'assistant',
        isError: true,
        retryText: trimmed,
        retryReplyTo: replyContext,
        text: '**API Key Gemini belum diisi.** Tempel API Key gratis dari aistudio.google.com pada Pengaturan atau tombol kunci di atas.\n\n'
            'Analisis lokal saat ini:\n'
            '- **Total Saldo**: ${formatRupiah(getTotalAllBalance())}\n'
            '- **Dana Siap Pakai**: ${formatRupiah(h.totalSafe)}\n'
            '- **Status**: ${h.message}',
        time: DateTime.now().toIso8601String(),
      ));
      _saveAiChat();
      notifyListeners();
      return;
    }

    isAiLoading = true;
    aiLoadingStatus = 'Menganalisis data keuanganmu...';
    notifyListeners();

    final prior = aiChatHistory.length > 1 ? aiChatHistory.sublist(0, aiChatHistory.length - 1) : <AiChatMessage>[];
    final result = await GeminiService.ask(
      apiKey: geminiApiKey,
      financialSnapshot: _buildFinancialSnapshotForAi(),
      question: trimmed,
      recentMessages: prior,
      replyTo: replyContext,
      onStatus: (msg) {
        aiLoadingStatus = msg;
        notifyListeners();
      },
    );

    isAiLoading = false;
    aiLoadingStatus = 'Menganalisis data keuanganmu...';
    if (result.reply != null) {
      aiChatHistory.add(AiChatMessage(
        role: 'assistant',
        text: result.reply!,
        time: DateTime.now().toIso8601String(),
      ));
    } else {
      final errDetail = result.error ?? 'gagal terhubung';
      final isOverloaded = isRetryableGeminiError(result.statusCode, errDetail);
      final String friendlyText;
      if (isOverloaded) {
        friendlyText = 'Server Gemini 3.8 Flash sedang padat.\n'
            'Sudah dicoba ulang otomatis ${result.attempts}x, tetapi server Google masih antre ($errDetail). Coba lagi beberapa saat lagi.';
      } else if (result.statusCode == 429) {
        friendlyText = 'Batas permintaan API Key gratis sedang penuh (HTTP 429).\n'
            'Tunggu sekitar 1 menit lalu coba lagi, atau cek kuota di aistudio.google.com.';
      } else if (result.statusCode == 401 || result.statusCode == 403 || result.statusCode == 400) {
        friendlyText = 'Permintaan ditolak oleh Gemini API ($errDetail).\n'
            'Periksa kembali Gemini API Key kamu di Pengaturan.';
      } else {
        friendlyText = 'Gagal terhubung ke Gemini API ($errDetail).\n'
            'Periksa koneksi internet HP kamu lalu coba lagi.';
      }
      aiChatHistory.add(AiChatMessage(
        role: 'assistant',
        isError: true,
        retryText: trimmed,
        retryReplyTo: replyContext,
        text: friendlyText,
        time: DateTime.now().toIso8601String(),
      ));
    }
    _saveAiChat();
    notifyListeners();
  }
}
