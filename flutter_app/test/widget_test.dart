import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jordi_wallet/models/wallet_models.dart';
import 'package:jordi_wallet/services/gemini_service.dart';
import 'package:jordi_wallet/state/wallet_store.dart';
import 'package:jordi_wallet/theme/app_theme.dart';
import 'package:jordi_wallet/utils/formatters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('HTML v2.0.2 JSON state restores cleanly into Flutter WalletState', () {
    final htmlBackup = {
      'theme': 'dark',
      'activeWallets': ['cash', 'seabank', 'shopeepay'],
      'favoriteWallets': ['cash', 'seabank', 'shopeepay'],
      'savingsWallet': 'seabank',
      'wallets': {'cash': 250000, 'seabank': 1500000, 'shopeepay': 500000},
      'seabankTarget': 500000,
      'savings': {
        'accumulated': 500000,
        'monthlyTarget': 500000,
        'history': [],
        'usedHistory': [],
      },
      'installments': [
        {
          'id': 'inst_1',
          'name': 'SPayLater HP',
          'monthlyAmount': 200000,
          'tenor': 3,
          'initialPaid': 2,
          'dueDay': 25,
          'startMonth': '2026-10',
          'notes': '',
          'type': 'paylater',
          'wallet': 'shopeepay',
          'payments': [],
        }
      ],
      'wishlist': [],
      'transactions': [
        {
          'id': 'tx_1',
          'type': 'topup',
          'incomeSubType': 'pasif',
          'wallet': 'cash',
          'amount': 250000,
          'note': 'Bonus',
          'date': '2026-12-27T01:00:00.000Z',
        }
      ],
    };

    final restored = WalletState.fromJson(htmlBackup);
    expect(restored.theme, 'dark');
    expect(restored.wallets['shopeepay'], 500000);
    expect(restored.transactions.first.incomeSubType, 'pasif');
    expect(restored.installments.length, 1);

    final reEncoded = jsonDecode(jsonEncode(restored.toJson())) as Map<String, dynamic>;
    expect(reEncoded['savingsWallet'], 'seabank');
  });

  test('WalletStore topup Utama/Pasif & installment category auto-deduct preserve category total', () async {
    SharedPreferences.setMockInitialValues({});
    final store = WalletStore();
    await store.init();

    expect(store.addTopup(wallet: 'shopeepay', amount: 1000000, incomeSubType: 'utama', note: 'Saldo awal'), isNull);
    expect(store.walletBalance('shopeepay'), 1000000);
    expect(store.state.transactions.first.incomeSubType, 'utama');

    expect(
      store.saveInstallment(
        name: 'Paylater A',
        type: 'paylater',
        monthlyAmount: 300000,
        tenor: 6,
        initialPaid: 1,
        dueDay: 28,
        startMonth: addMonthsToKey(getMonthKey(), -1),
        wallet: 'shopeepay',
        notes: '',
      ),
      isNull,
    );
    expect(
      store.saveInstallment(
        name: 'Paylater B',
        type: 'paylater',
        monthlyAmount: 200000,
        tenor: 3,
        initialPaid: 2,
        dueDay: 28,
        startMonth: addMonthsToKey(getMonthKey(), -2),
        wallet: 'shopeepay',
        notes: '',
      ),
      isNull,
    );

    final before = store.getInstallmentCategoryBreakdown().firstWhere((c) => c.meta.id == 'paylater');
    expect(before.totalThisMonth, 500000);
    expect(before.unpaidThisMonth, 500000);

    final res = store.payInstallmentCategoryThisMonth('paylater');
    expect(res.error, isNull);
    expect(res.paidCount, 2);
    expect(res.totalDeducted, 500000);
    expect(store.walletBalance('shopeepay'), 500000);

    final after = store.getInstallmentCategoryBreakdown().firstWhere((c) => c.meta.id == 'paylater');
    expect(after.totalThisMonth, 500000);
    expect(after.paidThisMonth, 500000);
    expect(after.unpaidThisMonth, 0);
  });

  test('Gemini model is locked to gemini-3.8-flash and retry detection works', () {
    expect(kGeminiModel, 'gemini-3.8-flash');
    expect(stripAiModelFooter('Jawaban singkat\n\n*Model: gemini-3.8-flash*'), 'Jawaban singkat');
    expect(isRetryableGeminiError(503, 'Service Unavailable'), isTrue);
    expect(isRetryableGeminiError(200, 'This model is currently experiencing high demand.'), isTrue);
    expect(isRetryableGeminiError(403, 'API key not valid'), isFalse);
  });

  test('Editing income/topup metadata after spending does NOT inflate wallet balance', () async {
    SharedPreferences.setMockInitialValues({});
    final store = WalletStore();
    await store.init();

    // User adds 1,000,000 income ("Remunerasi"), then spends 800,000 -> balance is 200,000
    expect(store.addTopup(wallet: 'bjb', amount: 1000000, incomeSubType: 'utama', note: 'Remunerasi'), isNull);
    final incomeTxId = store.state.transactions.first.id;
    expect(store.addExpense(wallet: 'bjb', amount: 800000, category: 'makan', note: 'Belanja'), isNull);
    expect(store.walletBalance('bjb'), 200000);

    // Edit ONLY note & subtype ("Remunerasi" -> "Gaji", utama -> gaji) keeping same 1,000,000 amount
    final err1 = store.editTransaction(
      txId: incomeTxId,
      newAmount: 1000000,
      note: 'Gaji',
      date: DateTime(2026, 12, 22),
      wallet: 'bjb',
      incomeSubType: 'gaji',
    );
    expect(err1, isNull);
    expect(store.walletBalance('bjb'), 200000);

    // Also test adjusting amount slightly (1,000,000 -> 950,000): balance must drop by exact 50,000 -> 150,000
    final err2 = store.editTransaction(
      txId: incomeTxId,
      newAmount: 950000,
      note: 'Gaji',
      date: DateTime(2026, 12, 22),
      wallet: 'bjb',
      incomeSubType: 'gaji',
    );
    expect(err2, isNull);
    expect(store.walletBalance('bjb'), 150000);

    // Also test transfer note edit after recipient spent money
    expect(store.addTransfer(fromWallet: 'bjb', toWallet: 'cash', amount: 100000, note: 'Tarik'), isNull);
    final transferTxId = store.state.transactions.first.id;
    expect(store.addExpense(wallet: 'cash', amount: 80000, category: 'jajan', note: 'Kopi'), isNull);
    expect(store.walletBalance('bjb'), 50000);
    expect(store.walletBalance('cash'), 20000);

    final err3 = store.editTransaction(
      txId: transferTxId,
      newAmount: 100000,
      note: 'Tarik tunai',
      date: DateTime(2026, 12, 27),
      fromWallet: 'bjb',
      toWallet: 'cash',
    );
    expect(err3, isNull);
    expect(store.walletBalance('bjb'), 50000);
    expect(store.walletBalance('cash'), 20000);
  });

  test('All 4 app themes and widget theme-sync styles persist cleanly', () async {
    SharedPreferences.setMockInitialValues({});
    final store = WalletStore();
    await store.init();

    // Default widget style follows active theme automatically
    expect(store.widgetStyle, 'auto');

    for (final themeId in ['light', 'dark', 'soft_gradient', 'modern_glass']) {
      store.setTheme(themeId);
      expect(store.state.theme, themeId);
      expect(store.widgetStyle, 'auto');
      expect(store.effectiveWidgetStyle, themeId);
      final restored = WalletState.fromJson(store.state.toJson());
      expect(restored.theme, themeId);
      final themeData = AppTheme.buildForId(themeId);
      final colors = themeData.extension<AppColors>();
      expect(colors, isNotNull);
      expect(colors!.kind.id, themeId);
    }

    expect(AppColors.modernGlass.isGlass, isTrue);
    expect(AppColors.modernGlass.activeNeonShadows, isNotEmpty);
    expect(AppColors.softGradient.isSoftGradient, isTrue);

    for (final style in ['emerald', 'dark', 'light', 'soft_gradient', 'modern_glass', 'auto']) {
      store.setWidgetStyle(style);
      expect(store.widgetStyle, style);
    }
    store.setWidgetStyle('glass');
    expect(store.widgetStyle, 'modern_glass');
  });

  test('Dana Siap Pakai reserves unpaid installments & monthly bills without double-deducting, and monthly bills auto-reset next month', () async {
    SharedPreferences.setMockInitialValues({});
    final store = WalletStore();
    await store.init();

    // Starter monthly bills exist by default (Listrik, Air, BPJS Kesehatan, JHT, Oli Motor)
    expect(store.state.monthlyBills.length, 5);
    expect(store.state.monthlyBills.any((b) => b.name == 'Listrik'), isTrue);
    expect(store.state.monthlyBills.any((b) => b.name.contains('JHT')), isTrue);
    expect(store.state.monthlyBills.any((b) => b.name == 'Oli Motor'), isTrue);

    // User has Rp 1,000,000 in cash + unpaid HP installment Rp 500,000 due on the 25th
    final dec = DateTime(2026, 12, 10);
    expect(store.addTopup(wallet: 'cash', amount: 1000000, incomeSubType: 'utama', note: 'Gaji'), isNull);
    expect(
      store.saveInstallment(
        name: 'Cicilan HP',
        type: 'gadget',
        monthlyAmount: 500000,
        tenor: 12,
        initialPaid: 0,
        dueDay: 25,
        startMonth: '2026-12',
        wallet: 'cash',
        notes: '',
      ),
      isNull,
    );

    // Before paying: Dana Siap Pakai = 1,000,000 - 500,000 = 500,000
    expect(store.getTotalSafeSpendable(dec), 500000);

    // Pay HP installment -> wallet becomes 500,000, reservation drops to 0 -> Dana Siap Pakai STAYS 500,000 (no double deduct!)
    final instId = store.state.installments.first.id;
    expect(store.payInstallment(installmentId: instId, date: dec), isNull);
    expect(store.walletBalance('cash'), 500000);
    expect(store.getTotalSafeSpendable(dec), 500000);

    // Pay Listrik Rp 150,000 in December -> deducts wallet to 350,000, marks paid in 2026-12
    expect(store.payMonthlyBill(billId: 'bill_listrik', amount: 150000, wallet: 'cash', date: dec), isNull);
    expect(store.walletBalance('cash'), 350000);
    final decBills = store.getMonthlyBillsSummary(dec);
    expect(decBills.paidCount, 1);
    expect(decBills.paidItems.first.bill.id, 'bill_listrik');
    expect(decBills.paidItems.first.payment.amount, 150000);

    // When month rolls over to January 2027 -> Listrik auto-resets to unpaid and reserves last paid Rp 150,000!
    final jan = DateTime(2027, 1, 2);
    final janBills = store.getMonthlyBillsSummary(jan);
    expect(janBills.paidCount, 0);
    expect(janBills.unpaidCount, 5);
    expect(janBills.unpaidEstimateThisMonth, 150000);

    // Undo December Listrik payment -> wallet refunded back to 500,000
    store.undoMonthlyBillPaymentThisMonth('bill_listrik', dec);
    expect(store.walletBalance('cash'), 500000);
    expect(store.getMonthlyBillsSummary(dec).paidCount, 0);
  });
}
