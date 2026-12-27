package com.jordiwallet.flutter

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.view.View
import android.widget.RemoteViews

class JordiWalletWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        updateAll(context, appWidgetManager, appWidgetIds)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val action = intent.action
        if (action == ACTION_NEXT_SLIDE || action == ACTION_PREV_SLIDE || action == ACTION_TOGGLE_QUICK_ADD) {
            val manager = AppWidgetManager.getInstance(context)
            val targetId = intent.getIntExtra(
                AppWidgetManager.EXTRA_APPWIDGET_ID,
                AppWidgetManager.INVALID_APPWIDGET_ID
            )
            val widgetIds = if (targetId != AppWidgetManager.INVALID_APPWIDGET_ID) {
                intArrayOf(targetId)
            } else {
                manager.getAppWidgetIds(
                    ComponentName(context, JordiWalletWidgetProvider::class.java)
                )
            }
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            for (widgetId in widgetIds) {
                if (action == ACTION_TOGGLE_QUICK_ADD) {
                    val curOpen = prefs.getBoolean(quickAddKey(widgetId), false)
                    prefs.edit().putBoolean(quickAddKey(widgetId), !curOpen).apply()
                } else {
                    val cur = prefs.getInt(slideKey(widgetId), 0).coerceIn(0, SLIDE_COUNT - 1)
                    val next = if (action == ACTION_NEXT_SLIDE) {
                        (cur + 1) % SLIDE_COUNT
                    } else {
                        (cur - 1 + SLIDE_COUNT) % SLIDE_COUNT
                    }
                    prefs.edit()
                        .putInt(slideKey(widgetId), next)
                        .putBoolean(quickAddKey(widgetId), false)
                        .apply()
                }
                updateSingle(context, manager, widgetId)
            }
        }
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        super.onDeleted(context, appWidgetIds)
        val editor = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).edit()
        for (id in appWidgetIds) {
            editor.remove(slideKey(id))
            editor.remove(quickAddKey(id))
        }
        editor.apply()
    }

    companion object {
        const val PREFS_NAME = "jordi_wallet_widget"
        const val ACTION_NEXT_SLIDE = "com.jordiwallet.flutter.ACTION_NEXT_SLIDE"
        const val ACTION_PREV_SLIDE = "com.jordiwallet.flutter.ACTION_PREV_SLIDE"
        const val ACTION_TOGGLE_QUICK_ADD = "com.jordiwallet.flutter.ACTION_TOGGLE_QUICK_ADD"
        private const val SLIDE_COUNT = 4

        private val SLIDE_TITLES = arrayOf(
            "Dompet Jordi · Saldo",
            "Dompet Jordi · 4 Favorit",
            "Dompet Jordi · Cicilan",
            "Dompet Jordi · Bulan Ini"
        )

        private fun slideKey(widgetId: Int) = "slide_index_$widgetId"
        private fun quickAddKey(widgetId: Int) = "quick_add_open_$widgetId"

        fun closeAllQuickAddMenus(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, JordiWalletWidgetProvider::class.java)
            )
            if (ids.isEmpty()) return
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val editor = prefs.edit()
            var changed = false
            for (id in ids) {
                if (prefs.getBoolean(quickAddKey(id), false)) {
                    editor.putBoolean(quickAddKey(id), false)
                    changed = true
                }
            }
            if (changed) {
                editor.apply()
                updateAll(context, manager, ids)
            }
        }

        fun updateAll(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetIds: IntArray
        ) {
            for (widgetId in appWidgetIds) {
                updateSingle(context, appWidgetManager, widgetId)
            }
        }

        private fun updateSingle(
            context: Context,
            appWidgetManager: AppWidgetManager,
            widgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val style = prefs.getString("widgetStyle", "emerald") ?: "emerald"
            val slide = prefs.getInt(slideKey(widgetId), 0).coerceIn(0, SLIDE_COUNT - 1)
            val quickAddOpen = prefs.getBoolean(quickAddKey(widgetId), false)

            val views = RemoteViews(context.packageName, R.layout.widget_jordi_wallet)

            // Theme colors & backgrounds matching all 4 app themes + classic emerald
            val bgRes: Int
            val tileRes: Int
            val navBtnRes: Int
            val primaryText: Int
            val secondaryText: Int
            val accentText: Int
            when (style) {
                "modern_glass", "glass" -> {
                    bgRes = R.drawable.widget_bg_glass
                    tileRes = R.drawable.widget_tile_bg_glass
                    navBtnRes = R.drawable.widget_nav_btn_bg_glass
                    primaryText = Color.parseColor("#FFFFFF")
                    secondaryText = Color.parseColor("#94A3B8")
                    accentText = Color.parseColor("#FFFFFF")
                }
                "soft_gradient" -> {
                    bgRes = R.drawable.widget_bg_soft_gradient
                    tileRes = R.drawable.widget_tile_bg_soft_gradient
                    navBtnRes = R.drawable.widget_nav_btn_bg_soft_gradient
                    primaryText = Color.parseColor("#152622")
                    secondaryText = Color.parseColor("#47605A")
                    accentText = Color.parseColor("#1A7F64")
                }
                "dark" -> {
                    bgRes = R.drawable.widget_bg_dark
                    tileRes = R.drawable.widget_tile_bg_dark
                    navBtnRes = R.drawable.widget_tile_bg_dark
                    primaryText = Color.parseColor("#F1F7F4")
                    secondaryText = Color.parseColor("#A9BFB6")
                    accentText = Color.parseColor("#6EE7B7")
                }
                "light" -> {
                    bgRes = R.drawable.widget_bg_light
                    tileRes = R.drawable.widget_tile_bg_light
                    navBtnRes = R.drawable.widget_nav_btn_bg_light
                    primaryText = Color.parseColor("#0F1F1A")
                    secondaryText = Color.parseColor("#415950")
                    accentText = Color.parseColor("#065F46")
                }
                else -> {
                    bgRes = R.drawable.widget_bg
                    tileRes = R.drawable.widget_tile_bg
                    navBtnRes = R.drawable.widget_nav_btn_bg
                    primaryText = Color.parseColor("#FFFFFF")
                    secondaryText = Color.parseColor("#D1FAE5")
                    accentText = Color.parseColor("#A7F3D0")
                }
            }

            views.setInt(R.id.widgetRoot, "setBackgroundResource", bgRes)
            views.setInt(R.id.widgetQuickAddBtn, "setBackgroundResource", navBtnRes)
            views.setInt(R.id.widgetPrevBtn, "setBackgroundResource", navBtnRes)
            views.setInt(R.id.widgetNextBtn, "setBackgroundResource", navBtnRes)
            for (tileId in intArrayOf(
                R.id.s1Tile1, R.id.s1Tile2,
                R.id.s2Tile0, R.id.s2Tile1, R.id.s2Tile2, R.id.s2Tile3,
                R.id.s3Tile1, R.id.s3Tile2,
                R.id.s4Tile1, R.id.s4Tile2,
                R.id.widgetQuickExpenseBtn, R.id.widgetQuickIncomeBtn, R.id.widgetQuickTopupBtn
            )) {
                views.setInt(tileId, "setBackgroundResource", tileRes)
            }

            // Text colors
            views.setTextColor(R.id.widgetSlideTitle, accentText)
            views.setTextColor(R.id.widgetUpdatedAt, secondaryText)
            views.setTextColor(R.id.widgetSlidePage, secondaryText)
            views.setTextColor(R.id.widgetQuickAddBtn, primaryText)
            views.setTextColor(R.id.widgetPrevBtn, primaryText)
            views.setTextColor(R.id.widgetNextBtn, primaryText)

            for (pid in intArrayOf(
                R.id.widgetTotalBalance, R.id.widgetSafeSpendable, R.id.widgetUnpaidInstallment,
                R.id.fav0Bal, R.id.fav1Bal, R.id.fav2Bal, R.id.fav3Bal,
                R.id.s3UnpaidHero, R.id.s3SavAmount, R.id.s3DueVal,
                R.id.s4IncVal, R.id.s4ExpVal,
                R.id.qaExpTitle, R.id.qaIncTitle, R.id.qaTopupTitle
            )) {
                views.setTextColor(pid, primaryText)
            }

            for (sid in intArrayOf(
                R.id.s1Tile1Lbl, R.id.s1Tile2Lbl, R.id.widgetMetaLine,
                R.id.fav0Name, R.id.fav1Name, R.id.fav2Name, R.id.fav3Name,
                R.id.s3InstRatio, R.id.s3SavLbl, R.id.s3DueLbl,
                R.id.s4IncLbl, R.id.s4ExpLbl, R.id.s4WishVal,
                R.id.qaExpSub, R.id.qaIncSub
            )) {
                views.setTextColor(sid, secondaryText)
            }

            // Header & static manual slide / quick-add sub-menu visibility
            views.setTextViewText(
                R.id.widgetSlideTitle,
                if (quickAddOpen) "Catatan Cepat" else SLIDE_TITLES[slide]
            )
            views.setTextViewText(R.id.widgetQuickAddBtn, if (quickAddOpen) "×" else "+")
            views.setTextViewText(R.id.widgetSlidePage, "${slide + 1}/$SLIDE_COUNT")
            views.setTextViewText(R.id.widgetUpdatedAt, prefs.getString("updatedAt", "") ?: "")

            views.setViewVisibility(R.id.slide1Saldo, if (!quickAddOpen && slide == 0) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.slide2Wallets, if (!quickAddOpen && slide == 1) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.slide3InstSavings, if (!quickAddOpen && slide == 2) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.slide4Cashflow, if (!quickAddOpen && slide == 3) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.slideQuickAdd, if (quickAddOpen) View.VISIBLE else View.GONE)

            // Slide 1 data
            val unpaid = prefs.getString("unpaidInstallment", "Lunas") ?: "Lunas"
            views.setTextViewText(R.id.widgetTotalBalance, prefs.getString("totalBalance", "Rp 0") ?: "Rp 0")
            views.setTextViewText(R.id.widgetSafeSpendable, prefs.getString("safeSpendable", "Rp 0") ?: "Rp 0")
            views.setTextViewText(R.id.widgetUnpaidInstallment, unpaid)
            views.setTextViewText(
                R.id.widgetMetaLine,
                prefs.getString("installmentMeta", "Ketuk untuk membuka Dompet Jordi") ?: ""
            )

            // Slide 2 data (4 Favorite Wallets)
            views.setTextViewText(R.id.fav0Name, prefs.getString("fav0Name", "Cash") ?: "Cash")
            views.setTextViewText(R.id.fav0Bal, prefs.getString("fav0Bal", "Rp 0") ?: "Rp 0")
            views.setTextViewText(R.id.fav1Name, prefs.getString("fav1Name", "Bank BJB") ?: "Bank BJB")
            views.setTextViewText(R.id.fav1Bal, prefs.getString("fav1Bal", "Rp 0") ?: "Rp 0")
            views.setTextViewText(R.id.fav2Name, prefs.getString("fav2Name", "SeaBank") ?: "SeaBank")
            views.setTextViewText(R.id.fav2Bal, prefs.getString("fav2Bal", "Rp 0") ?: "Rp 0")
            views.setTextViewText(R.id.fav3Name, prefs.getString("fav3Name", "ShopeePay") ?: "ShopeePay")
            views.setTextViewText(R.id.fav3Bal, prefs.getString("fav3Bal", "Rp 0") ?: "Rp 0")

            // Slide 3 data (Cicilan & Tabungan)
            views.setTextViewText(R.id.s3UnpaidHero, unpaid)
            views.setTextViewText(R.id.s3InstRatio, prefs.getString("instPaidRatio", "0/0 dibayar bulan ini") ?: "")
            views.setTextViewText(R.id.s3SavLbl, prefs.getString("savingsWalletLabel", "Tabungan") ?: "Tabungan")
            views.setTextViewText(R.id.s3SavAmount, prefs.getString("savingsAmount", "Rp 0") ?: "Rp 0")
            views.setTextViewText(R.id.s3DueVal, prefs.getString("nextDueLabel", "Tidak ada") ?: "Tidak ada")

            // Slide 4 data (Arus Kas Bulan Ini & Wishlist)
            views.setTextViewText(R.id.s4IncVal, prefs.getString("monthIncome", "Rp 0") ?: "Rp 0")
            views.setTextViewText(R.id.s4ExpVal, prefs.getString("monthExpense", "Rp 0") ?: "Rp 0")
            views.setTextViewText(R.id.s4WishVal, prefs.getString("wishlistSummary", "Belum ada wishlist aktif") ?: "")

            // Header button PendingIntents: +, ‹, ›
            val toggleQaIntent = Intent(context, JordiWalletWidgetProvider::class.java).apply {
                action = ACTION_TOGGLE_QUICK_ADD
                `package` = context.packageName
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
            }
            views.setOnClickPendingIntent(
                R.id.widgetQuickAddBtn,
                PendingIntent.getBroadcast(
                    context,
                    widgetId * 10 + 0,
                    toggleQaIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
            )

            val prevIntent = Intent(context, JordiWalletWidgetProvider::class.java).apply {
                action = ACTION_PREV_SLIDE
                `package` = context.packageName
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
            }
            views.setOnClickPendingIntent(
                R.id.widgetPrevBtn,
                PendingIntent.getBroadcast(
                    context,
                    widgetId * 10 + 1,
                    prevIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
            )

            val nextIntent = Intent(context, JordiWalletWidgetProvider::class.java).apply {
                action = ACTION_NEXT_SLIDE
                `package` = context.packageName
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
            }
            views.setOnClickPendingIntent(
                R.id.widgetNextBtn,
                PendingIntent.getBroadcast(
                    context,
                    widgetId * 10 + 2,
                    nextIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
            )

            // Launch app (header + body)
            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val launchPi = PendingIntent.getActivity(
                context,
                widgetId * 10 + 3,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widgetHeaderTap, launchPi)
            views.setOnClickPendingIntent(R.id.widgetBodyTap, launchPi)

            // Quick-add sub-menu direct activity launch straight to the exact input sheet
            fun quickActionPi(reqOffset: Int, quickAction: String): PendingIntent {
                val qaIntent = Intent(context, MainActivity::class.java).apply {
                    action = "com.jordiwallet.flutter.QUICK_${quickAction.uppercase()}"
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
                    putExtra("quick_action", quickAction)
                }
                return PendingIntent.getActivity(
                    context,
                    widgetId * 10 + reqOffset,
                    qaIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
            }

            views.setOnClickPendingIntent(R.id.widgetQuickExpenseBtn, quickActionPi(4, "expense"))
            views.setOnClickPendingIntent(R.id.widgetQuickIncomeBtn, quickActionPi(5, "income"))
            views.setOnClickPendingIntent(R.id.widgetQuickTopupBtn, quickActionPi(6, "topup"))

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
