import 'package:flutter/services.dart';

class HomeWidgetBridge {
  static const MethodChannel _channel = MethodChannel('com.jordiwallet.flutter/widget');

  static Future<void> updateWidget({
    required String totalBalance,
    required String safeSpendable,
    required String unpaidInstallment,
    required String installmentMeta,
    required String savingsSummary,
    required String updatedAt,
  }) async {
    try {
      await _channel.invokeMethod('updateWidget', {
        'totalBalance': totalBalance,
        'safeSpendable': safeSpendable,
        'unpaidInstallment': unpaidInstallment,
        'installmentMeta': installmentMeta,
        'savingsSummary': savingsSummary,
        'updatedAt': updatedAt,
      });
    } catch (_) {
      // Non-Android or widget not added yet — safe no-op.
    }
  }
}
