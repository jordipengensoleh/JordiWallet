import '../data/wallet_catalog.dart';
import '../utils/formatters.dart';

class SavingsHistoryEntry {
  final String id;
  final String monthKey;
  final String monthName;
  final int amount;
  final String achievedAt;

  const SavingsHistoryEntry({
    required this.id,
    required this.monthKey,
    required this.monthName,
    required this.amount,
    required this.achievedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'monthKey': monthKey,
        'monthName': monthName,
        'amount': amount,
        'achievedAt': achievedAt,
      };

  factory SavingsHistoryEntry.fromJson(Map<String, dynamic> json) {
    return SavingsHistoryEntry(
      id: (json['id'] ?? 'hist_${DateTime.now().millisecondsSinceEpoch}').toString(),
      monthKey: (json['monthKey'] ?? getMonthKey()).toString(),
      monthName: (json['monthName'] ?? monthKeyToLabel(getMonthKey())).toString(),
      amount: _toInt(json['amount']),
      achievedAt: (json['achievedAt'] ?? DateTime.now().toIso8601String()).toString(),
    );
  }
}

class SavingsUsedEntry {
  final String id;
  final int amount;
  final String reason;
  final String mode; // unlock_only | deduct_wallet
  final String? txId;
  final String walletId;
  final String date;

  const SavingsUsedEntry({
    required this.id,
    required this.amount,
    required this.reason,
    required this.mode,
    this.txId,
    required this.walletId,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'reason': reason,
        'mode': mode,
        'txId': txId,
        'walletId': walletId,
        'date': date,
      };

  factory SavingsUsedEntry.fromJson(Map<String, dynamic> json) {
    return SavingsUsedEntry(
      id: (json['id'] ?? 'used_${DateTime.now().millisecondsSinceEpoch}').toString(),
      amount: _toInt(json['amount']),
      reason: (json['reason'] ?? 'Tabungan terpakai').toString(),
      mode: (json['mode'] ?? 'unlock_only').toString(),
      txId: json['txId']?.toString(),
      walletId: (json['walletId'] ?? 'seabank').toString(),
      date: (json['date'] ?? DateTime.now().toIso8601String()).toString(),
    );
  }
}

class SavingsState {
  int accumulated;
  int monthlyTarget;
  List<SavingsHistoryEntry> history;
  List<SavingsUsedEntry> usedHistory;

  SavingsState({
    required this.accumulated,
    required this.monthlyTarget,
    required this.history,
    required this.usedHistory,
  });

  Map<String, dynamic> toJson() => {
        'accumulated': accumulated,
        'monthlyTarget': monthlyTarget,
        'history': history.map((e) => e.toJson()).toList(),
        'usedHistory': usedHistory.map((e) => e.toJson()).toList(),
      };

  factory SavingsState.fromJson(Map<String, dynamic>? json, {int fallbackTarget = 500000}) {
    if (json == null) {
      return SavingsState(accumulated: 0, monthlyTarget: fallbackTarget, history: [], usedHistory: []);
    }
    final rawHist = json['history'] is List ? json['history'] as List : const [];
    final rawUsed = json['usedHistory'] is List ? json['usedHistory'] as List : const [];
    final target = _toInt(json['monthlyTarget']);
    return SavingsState(
      accumulated: _toInt(json['accumulated']),
      monthlyTarget: target > 0 ? target : fallbackTarget,
      history: rawHist.whereType<Map>().map((e) => SavingsHistoryEntry.fromJson(Map<String, dynamic>.from(e))).toList(),
      usedHistory: rawUsed.whereType<Map>().map((e) => SavingsUsedEntry.fromJson(Map<String, dynamic>.from(e))).toList(),
    );
  }
}

class SavingsMetrics {
  final String savingsWalletId;
  final String savingsWalletName;
  final int accumulated;
  final int monthlyTarget;
  final int sbBalance;
  final int totalUsed;
  final List<SavingsUsedEntry> usedHistory;
  final int currentMonthSaved;
  final bool isCurrentMonthFulfilled;
  final bool isMonthTargetAchieved;
  final int totalCommitted;
  final int safeToSpend;
  final int encroachedAmount;
  final bool isBelowTarget;
  final bool isAtLimit;
  final int progressPct;
  final String currentMonthKey;
  final String currentMonthName;

  const SavingsMetrics({
    required this.savingsWalletId,
    required this.savingsWalletName,
    required this.accumulated,
    required this.monthlyTarget,
    required this.sbBalance,
    required this.totalUsed,
    required this.usedHistory,
    required this.currentMonthSaved,
    required this.isCurrentMonthFulfilled,
    required this.isMonthTargetAchieved,
    required this.totalCommitted,
    required this.safeToSpend,
    required this.encroachedAmount,
    required this.isBelowTarget,
    required this.isAtLimit,
    required this.progressPct,
    required this.currentMonthKey,
    required this.currentMonthName,
  });
}

class WalletTransaction {
  final String id;
  final String type; // expense | income | topup | transfer
  String? wallet;
  String? fromWallet;
  String? toWallet;
  String? category;
  String? incomeSubType; // utama | pasif | gaji
  int amount;
  String note;
  String date;
  String? installmentId;
  String? monthlyBillId;

  WalletTransaction({
    required this.id,
    required this.type,
    this.wallet,
    this.fromWallet,
    this.toWallet,
    this.category,
    this.incomeSubType,
    required this.amount,
    required this.note,
    required this.date,
    this.installmentId,
    this.monthlyBillId,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'id': id,
      'type': type,
      'amount': amount,
      'note': note,
      'date': date,
    };
    if (wallet != null) map['wallet'] = wallet;
    if (fromWallet != null) map['fromWallet'] = fromWallet;
    if (toWallet != null) map['toWallet'] = toWallet;
    if (category != null) map['category'] = category;
    if (incomeSubType != null) map['incomeSubType'] = incomeSubType;
    if (installmentId != null) map['installmentId'] = installmentId;
    if (monthlyBillId != null) map['monthlyBillId'] = monthlyBillId;
    return map;
  }

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: (json['id'] ?? 'tx_${DateTime.now().millisecondsSinceEpoch}').toString(),
      type: (json['type'] ?? 'expense').toString(),
      wallet: json['wallet']?.toString(),
      fromWallet: json['fromWallet']?.toString(),
      toWallet: json['toWallet']?.toString(),
      category: json['category']?.toString(),
      incomeSubType: json['incomeSubType']?.toString(),
      amount: _toInt(json['amount']),
      note: (json['note'] ?? '').toString(),
      date: (json['date'] ?? DateTime.now().toIso8601String()).toString(),
      installmentId: json['installmentId']?.toString(),
      monthlyBillId: json['monthlyBillId']?.toString(),
    );
  }
}

class InstallmentPayment {
  final String monthKey;
  final String txId;
  int amount;
  String wallet;
  String date;

  InstallmentPayment({
    required this.monthKey,
    required this.txId,
    required this.amount,
    required this.wallet,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'monthKey': monthKey,
        'txId': txId,
        'amount': amount,
        'wallet': wallet,
        'date': date,
      };

  factory InstallmentPayment.fromJson(Map<String, dynamic> json) {
    return InstallmentPayment(
      monthKey: (json['monthKey'] ?? getMonthKey()).toString(),
      txId: (json['txId'] ?? '').toString(),
      amount: _toInt(json['amount']),
      wallet: (json['wallet'] ?? 'cash').toString(),
      date: (json['date'] ?? DateTime.now().toIso8601String()).toString(),
    );
  }
}

class InstallmentItem {
  final String id;
  String name;
  int monthlyAmount;
  int tenor;
  int initialPaid;
  int dueDay;
  String startMonth;
  String notes;
  String type;
  String wallet;
  List<InstallmentPayment> payments;
  final String createdAt;

  InstallmentItem({
    required this.id,
    required this.name,
    required this.monthlyAmount,
    required this.tenor,
    required this.initialPaid,
    required this.dueDay,
    required this.startMonth,
    required this.notes,
    required this.type,
    required this.wallet,
    required this.payments,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'monthlyAmount': monthlyAmount,
        'tenor': tenor,
        'initialPaid': initialPaid,
        'dueDay': dueDay,
        'startMonth': startMonth,
        'notes': notes,
        'type': type,
        'wallet': wallet,
        'payments': payments.map((p) => p.toJson()).toList(),
        'createdAt': createdAt,
      };

  factory InstallmentItem.fromJson(Map<String, dynamic> json, {String fallbackWallet = 'cash'}) {
    final rawPayments = json['payments'] is List ? json['payments'] as List : const [];
    return InstallmentItem(
      id: (json['id'] ?? 'inst_${DateTime.now().millisecondsSinceEpoch}').toString(),
      name: (json['name'] ?? '').toString(),
      monthlyAmount: _toInt(json['monthlyAmount']),
      tenor: _toInt(json['tenor']),
      initialPaid: _toInt(json['initialPaid']),
      dueDay: (_toInt(json['dueDay'])).clamp(1, 31),
      startMonth: (json['startMonth'] ?? getMonthKey()).toString(),
      notes: (json['notes'] ?? '').toString(),
      type: (json['type'] ?? 'lainnya').toString(),
      wallet: (json['wallet'] ?? fallbackWallet).toString(),
      payments: rawPayments
          .whereType<Map>()
          .map((e) => InstallmentPayment.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      createdAt: (json['createdAt'] ?? DateTime.now().toIso8601String()).toString(),
    );
  }
}

class InstallmentStatus {
  final String curKey;
  final int tenor;
  final bool isOpenEnded;
  final int paidCount;
  final bool isFinished;
  final int? remainingCount;
  final int? remainingDebt;
  final InstallmentPayment? paidThisMonth;
  final bool notStartedYet;
  final int dueDay;
  final int daysToDue;
  final bool billThisMonth;
  final String status; // finished | paid | not_started | overdue | today | soon | upcoming
  final String? payoffKey;
  final int progressPct;

  const InstallmentStatus({
    required this.curKey,
    required this.tenor,
    required this.isOpenEnded,
    required this.paidCount,
    required this.isFinished,
    required this.remainingCount,
    required this.remainingDebt,
    required this.paidThisMonth,
    required this.notStartedYet,
    required this.dueDay,
    required this.daysToDue,
    required this.billThisMonth,
    required this.status,
    required this.payoffKey,
    required this.progressPct,
  });
}

class InstallmentWithStatus {
  final InstallmentItem item;
  final InstallmentStatus status;
  const InstallmentWithStatus(this.item, this.status);
}

class InstallmentCategorySummary {
  final InstallmentTypeMeta meta;
  int totalCount = 0;
  int activeCount = 0;
  int billCount = 0;
  int paidCount = 0;
  int unpaidCount = 0;
  int totalThisMonth = 0;
  int paidThisMonth = 0;
  int unpaidThisMonth = 0;
  int totalRemainingDebt = 0;
  int totalRemainingCount = 0;
  bool hasOpenEndedRemaining = false;
  final List<InstallmentWithStatus> unpaidItems = [];

  InstallmentCategorySummary(this.meta);
}

class InstallmentSummary {
  final int totalThisMonth;
  final int paidAmount;
  final int unpaidAmount;
  final int billCount;
  final int paidCount;
  final int unpaidCount;
  final int overdueCount;
  final int dueSoonCount;
  final int activeCount;
  final int finishedCount;
  final int totalMonthlyCommitment;
  final int totalRemainingDebt;
  final InstallmentWithStatus? nextDue;
  final int? ratioPct;

  const InstallmentSummary({
    required this.totalThisMonth,
    required this.paidAmount,
    required this.unpaidAmount,
    required this.billCount,
    required this.paidCount,
    required this.unpaidCount,
    required this.overdueCount,
    required this.dueSoonCount,
    required this.activeCount,
    required this.finishedCount,
    required this.totalMonthlyCommitment,
    required this.totalRemainingDebt,
    required this.nextDue,
    required this.ratioPct,
  });
}

class MonthlyBillPayment {
  final String monthKey; // YYYY-MM (auto-resets each calendar month)
  final String txId;
  int amount;
  String wallet;
  String date;

  MonthlyBillPayment({
    required this.monthKey,
    required this.txId,
    required this.amount,
    required this.wallet,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'monthKey': monthKey,
        'txId': txId,
        'amount': amount,
        'wallet': wallet,
        'date': date,
      };

  factory MonthlyBillPayment.fromJson(Map<String, dynamic> json) {
    return MonthlyBillPayment(
      monthKey: (json['monthKey'] ?? getMonthKey()).toString(),
      txId: (json['txId'] ?? '').toString(),
      amount: _toInt(json['amount']),
      wallet: (json['wallet'] ?? 'cash').toString(),
      date: (json['date'] ?? DateTime.now().toIso8601String()).toString(),
    );
  }
}

class MonthlyBillItem {
  final String id;
  String name;
  int defaultAmount;
  int? dueDay; // optional 1..31
  String iconKey; // bolt | water | bpjs | jht | oli | wifi | bill
  String wallet;
  String notes;
  List<MonthlyBillPayment> payments;
  final String createdAt;

  MonthlyBillItem({
    required this.id,
    required this.name,
    required this.defaultAmount,
    this.dueDay,
    required this.iconKey,
    required this.wallet,
    required this.notes,
    required this.payments,
    required this.createdAt,
  });

  /// Reserves default estimate if set, otherwise falls back to last paid amount.
  int get effectiveEstimate {
    if (defaultAmount > 0) return defaultAmount;
    if (payments.isNotEmpty) return payments.last.amount;
    return 0;
  }

  MonthlyBillPayment? paymentForMonth(String monthKey) {
    for (final p in payments) {
      if (p.monthKey == monthKey) return p;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'defaultAmount': defaultAmount,
        if (dueDay != null) 'dueDay': dueDay,
        'iconKey': iconKey,
        'wallet': wallet,
        'notes': notes,
        'payments': payments.map((p) => p.toJson()).toList(),
        'createdAt': createdAt,
      };

  factory MonthlyBillItem.fromJson(Map<String, dynamic> json, {String fallbackWallet = 'cash'}) {
    final rawPayments = json['payments'] is List ? json['payments'] as List : const [];
    final rawDue = json['dueDay'];
    final parsedDue = rawDue == null ? null : _toInt(rawDue).clamp(1, 31);
    return MonthlyBillItem(
      id: (json['id'] ?? 'bill_${DateTime.now().millisecondsSinceEpoch}').toString(),
      name: (json['name'] ?? '').toString(),
      defaultAmount: _toInt(json['defaultAmount']),
      dueDay: parsedDue != null && parsedDue > 0 ? parsedDue : null,
      iconKey: (json['iconKey'] ?? 'bill').toString(),
      wallet: (json['wallet'] ?? fallbackWallet).toString(),
      notes: (json['notes'] ?? '').toString(),
      payments: rawPayments
          .whereType<Map>()
          .map((e) => MonthlyBillPayment.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      createdAt: (json['createdAt'] ?? DateTime.now().toIso8601String()).toString(),
    );
  }

  static List<MonthlyBillItem> defaultStarterBills({String wallet = 'cash'}) {
    final now = DateTime.now().toIso8601String();
    return [
      MonthlyBillItem(id: 'bill_listrik', name: 'Listrik', defaultAmount: 0, iconKey: 'bolt', wallet: wallet, notes: 'Token / tagihan PLN bulanan', payments: [], createdAt: now),
      MonthlyBillItem(id: 'bill_air', name: 'Air', defaultAmount: 0, iconKey: 'water', wallet: wallet, notes: 'PDAM / tagihan air', payments: [], createdAt: now),
      MonthlyBillItem(id: 'bill_bpjs', name: 'BPJS Kesehatan', defaultAmount: 0, iconKey: 'bpjs', wallet: wallet, notes: 'Iuran BPJS bulanan', payments: [], createdAt: now),
      MonthlyBillItem(id: 'bill_jht', name: 'BPJS Ketenagakerjaan (JHT)', defaultAmount: 0, iconKey: 'jht', wallet: wallet, notes: 'Jaminan Hari Tua', payments: [], createdAt: now),
      MonthlyBillItem(id: 'bill_oli', name: 'Oli Motor', defaultAmount: 0, iconKey: 'oli', wallet: wallet, notes: 'Ganti oli rutin bulanan', payments: [], createdAt: now),
    ];
  }
}

class MonthlyBillsSummary {
  final String monthKey;
  final int totalCount;
  final int paidCount;
  final int unpaidCount;
  final int paidAmountThisMonth;
  final int unpaidEstimateThisMonth;
  final List<MonthlyBillItem> unpaidItems;
  final List<({MonthlyBillItem bill, MonthlyBillPayment payment})> paidItems;

  const MonthlyBillsSummary({
    required this.monthKey,
    required this.totalCount,
    required this.paidCount,
    required this.unpaidCount,
    required this.paidAmountThisMonth,
    required this.unpaidEstimateThisMonth,
    required this.unpaidItems,
    required this.paidItems,
  });
}

class WishlistItem {
  final String id;
  String title;
  int price;
  String category;
  String notes;
  bool isAchieved;
  String? achievedAt;
  final String createdAt;

  WishlistItem({
    required this.id,
    required this.title,
    required this.price,
    required this.category,
    required this.notes,
    required this.isAchieved,
    this.achievedAt,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'price': price,
        'category': category,
        'notes': notes,
        'isAchieved': isAchieved,
        'achievedAt': achievedAt,
        'createdAt': createdAt,
      };

  factory WishlistItem.fromJson(Map<String, dynamic> json) {
    return WishlistItem(
      id: (json['id'] ?? 'wl_${DateTime.now().millisecondsSinceEpoch}').toString(),
      title: (json['title'] ?? '').toString(),
      price: _toInt(json['price']),
      category: (json['category'] ?? 'lainnya').toString(),
      notes: (json['notes'] ?? '').toString(),
      isAchieved: json['isAchieved'] == true,
      achievedAt: json['achievedAt']?.toString(),
      createdAt: (json['createdAt'] ?? DateTime.now().toIso8601String()).toString(),
    );
  }
}

class AiReplyQuote {
  final String role;
  final String text;
  const AiReplyQuote({required this.role, required this.text});

  Map<String, dynamic> toJson() => {'role': role, 'text': text};

  factory AiReplyQuote.fromJson(Map<String, dynamic> json) {
    return AiReplyQuote(
      role: (json['role'] ?? 'assistant').toString(),
      text: (json['text'] ?? '').toString(),
    );
  }
}

class AiChatMessage {
  final String role; // user | assistant
  final String text;
  final String time;
  final AiReplyQuote? replyTo;
  final bool isError;
  final String? retryText;
  final AiReplyQuote? retryReplyTo;

  const AiChatMessage({
    required this.role,
    required this.text,
    required this.time,
    this.replyTo,
    this.isError = false,
    this.retryText,
    this.retryReplyTo,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'role': role,
      'text': text,
      'time': time,
    };
    if (replyTo != null) map['replyTo'] = replyTo!.toJson();
    if (isError) map['isError'] = true;
    if (retryText != null) map['retryText'] = retryText;
    if (retryReplyTo != null) map['retryReplyTo'] = retryReplyTo!.toJson();
    return map;
  }

  factory AiChatMessage.fromJson(Map<String, dynamic> json) {
    return AiChatMessage(
      role: (json['role'] ?? 'assistant').toString(),
      text: (json['text'] ?? '').toString(),
      time: (json['time'] ?? DateTime.now().toIso8601String()).toString(),
      replyTo: json['replyTo'] is Map ? AiReplyQuote.fromJson(Map<String, dynamic>.from(json['replyTo'] as Map)) : null,
      isError: json['isError'] == true,
      retryText: json['retryText']?.toString(),
      retryReplyTo: json['retryReplyTo'] is Map
          ? AiReplyQuote.fromJson(Map<String, dynamic>.from(json['retryReplyTo'] as Map))
          : null,
    );
  }
}

class WalletState {
  String activeTab;
  bool hideBalance;
  String theme; // light | dark
  List<String> activeWallets;
  List<String> favoriteWallets;
  Map<String, WalletMeta> customWallets;
  String savingsWallet;
  Map<String, int> wallets;
  int seabankTarget;
  SavingsState savings;
  List<WishlistItem> wishlist;
  List<InstallmentItem> installments;
  List<MonthlyBillItem> monthlyBills;
  bool monthlyBillsInitialized;
  String installmentFilter;
  String wishlistFilter;
  List<WalletTransaction> transactions;

  WalletState({
    required this.activeTab,
    required this.hideBalance,
    required this.theme,
    required this.activeWallets,
    required this.favoriteWallets,
    required this.customWallets,
    required this.savingsWallet,
    required this.wallets,
    required this.seabankTarget,
    required this.savings,
    required this.wishlist,
    required this.installments,
    required this.monthlyBills,
    required this.monthlyBillsInitialized,
    required this.installmentFilter,
    required this.wishlistFilter,
    required this.transactions,
  });

  factory WalletState.initial() {
    return WalletState(
      activeTab: 'all',
      hideBalance: false,
      theme: 'light',
      activeWallets: ['cash', 'bjb', 'seabank', 'shopeepay'],
      favoriteWallets: ['cash', 'bjb', 'seabank', 'shopeepay'],
      customWallets: {},
      savingsWallet: 'seabank',
      wallets: {'cash': 0, 'bjb': 0, 'seabank': 0, 'shopeepay': 0},
      seabankTarget: 500000,
      savings: SavingsState(accumulated: 0, monthlyTarget: 500000, history: [], usedHistory: []),
      wishlist: [],
      installments: [],
      monthlyBills: MonthlyBillItem.defaultStarterBills(wallet: 'cash'),
      monthlyBillsInitialized: true,
      installmentFilter: 'active',
      wishlistFilter: 'all',
      transactions: [],
    );
  }

  Map<String, dynamic> toJson() => {
        'activeTab': activeTab,
        'hideBalance': hideBalance,
        'theme': theme,
        'activeWallets': activeWallets,
        'favoriteWallets': favoriteWallets,
        'customWallets': customWallets.map((k, v) => MapEntry(k, v.toJson())),
        'savingsWallet': savingsWallet,
        'wallets': wallets,
        'seabankTarget': savings.monthlyTarget,
        'savings': savings.toJson(),
        'wishlist': wishlist.map((w) => w.toJson()).toList(),
        'installments': installments.map((i) => i.toJson()).toList(),
        'monthlyBills': monthlyBills.map((b) => b.toJson()).toList(),
        'monthlyBillsInitialized': monthlyBillsInitialized,
        'installmentFilter': installmentFilter,
        'wishlistFilter': wishlistFilter,
        'transactions': transactions.map((t) => t.toJson()).toList(),
      };

  factory WalletState.fromJson(Map<String, dynamic> json) {
    final walletsRaw = json['wallets'] is Map ? Map<String, dynamic>.from(json['wallets'] as Map) : <String, dynamic>{};
    final wallets = <String, int>{};
    walletsRaw.forEach((k, v) => wallets[k] = _toInt(v));
    if (wallets.isEmpty) {
      wallets.addAll({'cash': 0, 'bjb': 0, 'seabank': 0, 'shopeepay': 0});
    }

    final customRaw =
        json['customWallets'] is Map ? Map<String, dynamic>.from(json['customWallets'] as Map) : <String, dynamic>{};
    final customWallets = <String, WalletMeta>{};
    customRaw.forEach((k, v) {
      if (v is Map) customWallets[k] = WalletMeta.fromJson(Map<String, dynamic>.from(v));
    });

    final activeRaw = json['activeWallets'] is List
        ? (json['activeWallets'] as List).map((e) => e.toString()).toList()
        : <String>[];
    final activeWallets = activeRaw.isNotEmpty
        ? activeRaw.toSet().toList()
        : {...wallets.keys, 'cash', 'bjb', 'seabank', 'shopeepay'}.toList();

    for (final entry in wallets.entries) {
      if (entry.value > 0 && !activeWallets.contains(entry.key)) {
        activeWallets.add(entry.key);
      }
    }
    for (final id in activeWallets) {
      wallets.putIfAbsent(id, () => 0);
    }

    final favRaw = json['favoriteWallets'] is List
        ? (json['favoriteWallets'] as List).map((e) => e.toString()).where((id) => activeWallets.contains(id)).toSet().take(4).toList()
        : <String>[];
    final favoriteWallets = favRaw.isNotEmpty ? favRaw : activeWallets.take(4).toList();

    var savingsWallet = (json['savingsWallet'] ?? 'seabank').toString();
    if (!activeWallets.contains(savingsWallet)) {
      savingsWallet = activeWallets.contains('seabank') ? 'seabank' : activeWallets.first;
    }

    final sbTarget = _toInt(json['seabankTarget']);
    final savings = SavingsState.fromJson(
      json['savings'] is Map ? Map<String, dynamic>.from(json['savings'] as Map) : null,
      fallbackTarget: sbTarget > 0 ? sbTarget : 500000,
    );

    final fallbackW = activeWallets.first;
    final rawWishlist = json['wishlist'] is List ? json['wishlist'] as List : const [];
    final rawInst = json['installments'] is List ? json['installments'] as List : const [];
    final hasMonthlyBillsField = json.containsKey('monthlyBills') || json['monthlyBillsInitialized'] == true;
    final rawMonthlyBills = json['monthlyBills'] is List ? json['monthlyBills'] as List : const [];
    final parsedMonthlyBills = hasMonthlyBillsField
        ? rawMonthlyBills
            .whereType<Map>()
            .map((e) => MonthlyBillItem.fromJson(Map<String, dynamic>.from(e), fallbackWallet: fallbackW))
            .toList()
        : MonthlyBillItem.defaultStarterBills(wallet: fallbackW);
    final rawTx = json['transactions'] is List ? json['transactions'] as List : const [];

    const validThemes = {'light', 'dark', 'soft_gradient', 'modern_glass'};
    final parsedTheme = validThemes.contains(json['theme']) ? json['theme'].toString() : 'light';

    return WalletState(
      activeTab: (json['activeTab'] ?? 'all').toString(),
      hideBalance: json['hideBalance'] == true,
      theme: parsedTheme,
      activeWallets: activeWallets,
      favoriteWallets: favoriteWallets,
      customWallets: customWallets,
      savingsWallet: savingsWallet,
      wallets: wallets,
      seabankTarget: savings.monthlyTarget,
      savings: savings,
      wishlist: rawWishlist.whereType<Map>().map((e) => WishlistItem.fromJson(Map<String, dynamic>.from(e))).toList(),
      installments: rawInst
          .whereType<Map>()
          .map((e) => InstallmentItem.fromJson(Map<String, dynamic>.from(e), fallbackWallet: fallbackW))
          .toList(),
      monthlyBills: parsedMonthlyBills,
      monthlyBillsInitialized: true,
      installmentFilter: (json['installmentFilter'] ?? 'active').toString(),
      wishlistFilter: (json['wishlistFilter'] ?? 'all').toString(),
      transactions: rawTx.whereType<Map>().map((e) => WalletTransaction.fromJson(Map<String, dynamic>.from(e))).toList(),
    );
  }
}

int _toInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.round();
  if (v is String) return int.tryParse(v) ?? double.tryParse(v)?.round() ?? 0;
  return 0;
}
