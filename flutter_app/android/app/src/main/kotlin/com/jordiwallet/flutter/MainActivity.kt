package com.jordiwallet.flutter

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.jordiwallet.flutter/widget"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "updateWidget") {
                    val prefs = applicationContext.getSharedPreferences(
                        JordiWalletWidgetProvider.PREFS_NAME,
                        Context.MODE_PRIVATE
                    )
                    val editor = prefs.edit()
                    val keys = listOf(
                        "widgetStyle",
                        "updatedAt",
                        "totalBalance",
                        "safeSpendable",
                        "unpaidInstallment",
                        "installmentMeta",
                        "fav0Name", "fav0Bal",
                        "fav1Name", "fav1Bal",
                        "fav2Name", "fav2Bal",
                        "fav3Name", "fav3Bal",
                        "instPaidRatio",
                        "savingsWalletLabel",
                        "savingsAmount",
                        "nextDueLabel",
                        "monthIncome",
                        "monthExpense",
                        "wishlistSummary"
                    )
                    for (k in keys) {
                        val v = call.argument<String>(k)
                        if (v != null) editor.putString(k, v)
                    }
                    editor.apply()

                    val manager = AppWidgetManager.getInstance(applicationContext)
                    val ids = manager.getAppWidgetIds(
                        ComponentName(applicationContext, JordiWalletWidgetProvider::class.java)
                    )
                    if (ids.isNotEmpty()) {
                        JordiWalletWidgetProvider.updateAll(applicationContext, manager, ids)
                    }
                    result.success(true)
                } else {
                    result.notImplemented()
                }
            }
    }
}
