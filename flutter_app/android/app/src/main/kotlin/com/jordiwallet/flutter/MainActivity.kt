package com.jordiwallet.flutter

import android.Manifest
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.jordiwallet.flutter/widget"
    private var widgetChannel: MethodChannel? = null
    private var pendingQuickAction: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        captureQuickAction(intent, notifyLiveChannel = false)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        captureQuickAction(intent, notifyLiveChannel = true)
    }

    private fun captureQuickAction(intent: Intent?, notifyLiveChannel: Boolean) {
        val action = intent?.getStringExtra("quick_action") ?: return
        if (action != "expense" && action != "income" && action != "topup" && action != "bills") return
        intent.removeExtra("quick_action")
        JordiWalletWidgetProvider.closeAllQuickAddMenus(applicationContext)
        if (notifyLiveChannel && widgetChannel != null) {
            widgetChannel?.invokeMethod("onQuickAction", action)
        } else {
            pendingQuickAction = action
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
        widgetChannel = channel
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "consumeQuickAction" -> {
                    val act = pendingQuickAction
                    pendingQuickAction = null
                    result.success(act)
                }
                "syncDueReminders" -> {
                    val raw = call.argument<List<Map<*, *>>>("reminders") ?: emptyList()
                    DueReminderReceiver.syncReminders(applicationContext, raw)
                    result.success(true)
                }
                "requestNotificationPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        val granted = checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
                            PackageManager.PERMISSION_GRANTED
                        if (!granted) {
                            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 9021)
                        }
                        result.success(granted)
                    } else {
                        result.success(true)
                    }
                }
                "updateWidget" -> {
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
                        "wishlistSummary",
                        "billsRatio",
                        "billsPaidAmount",
                        "billsUnpaidEstimate",
                        "billsStatusLine"
                    )
                    for (k in keys) {
                        val v = call.argument<String>(k)
                        if (v != null) editor.putString(k, v)
                    }
                    // Sync app's hideBalance toggle into widget only when app toggle changed
                    val appHide = call.argument<Boolean>("hideBalance")
                    if (appHide != null) {
                        val hasPrev = prefs.contains(JordiWalletWidgetProvider.KEY_LAST_APP_HIDE)
                        val prevAppHide = prefs.getBoolean(JordiWalletWidgetProvider.KEY_LAST_APP_HIDE, false)
                        if (!hasPrev || prevAppHide != appHide) {
                            editor.putBoolean(JordiWalletWidgetProvider.KEY_PRIVACY_HIDDEN, appHide)
                            editor.putBoolean(JordiWalletWidgetProvider.KEY_LAST_APP_HIDE, appHide)
                        }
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
                }
                else -> result.notImplemented()
            }
        }
    }
}
