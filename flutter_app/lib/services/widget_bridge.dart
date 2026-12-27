import 'package:flutter/services.dart';

class HomeWidgetBridge {
  static const MethodChannel _channel = MethodChannel('com.jordiwallet.flutter/widget');

  static void setQuickActionHandler(void Function(String action)? handler) {
    if (handler == null) {
      _channel.setMethodCallHandler(null);
      return;
    }
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onQuickAction' && call.arguments is String) {
        handler(call.arguments as String);
      }
    });
  }

  static Future<String?> consumePendingQuickAction() async {
    try {
      final res = await _channel.invokeMethod<String>('consumeQuickAction');
      return res;
    } catch (_) {
      return null;
    }
  }

  static Future<void> updateWidget({
    required String widgetStyle, // emerald | dark | light
    required String updatedAt,
    // Slide 1: Ringkasan Saldo
    required String totalBalance,
    required String safeSpendable,
    required String unpaidInstallment,
    required String installmentMeta,
    // Slide 2: 4 Dompet Favorit
    required List<String> favNames,
    required List<String> favBalances,
    // Slide 3: Cicilan & Tabungan
    required String instPaidRatio,
    required String savingsWalletLabel,
    required String savingsAmount,
    required String nextDueLabel,
    // Slide 4: Arus Kas Bulan Ini & Wishlist
    required String monthIncome,
    required String monthExpense,
    required String wishlistSummary,
    // Slide 5: Tagihan Bulanan
    required String billsRatio,
    required String billsPaidAmount,
    required String billsUnpaidEstimate,
    required String billsStatusLine,
    required bool hideBalance,
  }) async {
    try {
      await _channel.invokeMethod('updateWidget', {
        'widgetStyle': widgetStyle,
        'updatedAt': updatedAt,
        'totalBalance': totalBalance,
        'safeSpendable': safeSpendable,
        'unpaidInstallment': unpaidInstallment,
        'installmentMeta': installmentMeta,
        'fav0Name': favNames.isNotEmpty ? favNames[0] : '-',
        'fav0Bal': favBalances.isNotEmpty ? favBalances[0] : '-',
        'fav1Name': favNames.length > 1 ? favNames[1] : '-',
        'fav1Bal': favBalances.length > 1 ? favBalances[1] : '-',
        'fav2Name': favNames.length > 2 ? favNames[2] : '-',
        'fav2Bal': favBalances.length > 2 ? favBalances[2] : '-',
        'fav3Name': favNames.length > 3 ? favNames[3] : '-',
        'fav3Bal': favBalances.length > 3 ? favBalances[3] : '-',
        'instPaidRatio': instPaidRatio,
        'savingsWalletLabel': savingsWalletLabel,
        'savingsAmount': savingsAmount,
        'nextDueLabel': nextDueLabel,
        'monthIncome': monthIncome,
        'monthExpense': monthExpense,
        'wishlistSummary': wishlistSummary,
        'billsRatio': billsRatio,
        'billsPaidAmount': billsPaidAmount,
        'billsUnpaidEstimate': billsUnpaidEstimate,
        'billsStatusLine': billsStatusLine,
        'hideBalance': hideBalance,
      });
    } catch (_) {
      // Non-Android or widget not added yet — safe no-op.
    }
  }

  /// Schedules native Android H-3 & due-day notifications for unpaid bills/installments.
  static Future<void> syncDueReminders(List<Map<String, dynamic>> reminders) async {
    try {
      await _channel.invokeMethod('syncDueReminders', {'reminders': reminders});
    } catch (_) {
      // Non-Android or unit test — safe no-op.
    }
  }

  /// Requests Android 13+ POST_NOTIFICATIONS runtime permission if needed.
  static Future<bool> requestNotificationPermission() async {
    try {
      final granted = await _channel.invokeMethod<bool>('requestNotificationPermission');
      return granted == true;
    } catch (_) {
      return false;
    }
  }
}
