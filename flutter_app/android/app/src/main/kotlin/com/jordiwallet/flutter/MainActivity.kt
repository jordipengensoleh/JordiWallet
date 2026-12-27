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
                    prefs.edit()
                        .putString("totalBalance", call.argument<String>("totalBalance") ?: "Rp 0")
                        .putString("safeSpendable", call.argument<String>("safeSpendable") ?: "Rp 0")
                        .putString("unpaidInstallment", call.argument<String>("unpaidInstallment") ?: "Lunas")
                        .putString("installmentMeta", call.argument<String>("installmentMeta") ?: "")
                        .putString("savingsSummary", call.argument<String>("savingsSummary") ?: "")
                        .putString("updatedAt", call.argument<String>("updatedAt") ?: "")
                        .apply()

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
