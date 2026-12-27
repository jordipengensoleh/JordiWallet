package com.jordiwallet.flutter

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class JordiWalletWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        updateAll(context, appWidgetManager, appWidgetIds)
    }

    companion object {
        const val PREFS_NAME = "jordi_wallet_widget"

        fun updateAll(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetIds: IntArray
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val totalBalance = prefs.getString("totalBalance", "Rp 0") ?: "Rp 0"
            val safeSpendable = prefs.getString("safeSpendable", "Rp 0") ?: "Rp 0"
            val unpaidInstallment = prefs.getString("unpaidInstallment", "Lunas") ?: "Lunas"
            val installmentMeta = prefs.getString("installmentMeta", "Ketuk untuk membuka Dompet Jordi") ?: ""
            val updatedAt = prefs.getString("updatedAt", "") ?: ""

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            for (widgetId in appWidgetIds) {
                val views = RemoteViews(context.packageName, R.layout.widget_jordi_wallet)
                views.setTextViewText(R.id.widgetTotalBalance, totalBalance)
                views.setTextViewText(R.id.widgetSafeSpendable, safeSpendable)
                views.setTextViewText(R.id.widgetUnpaidInstallment, unpaidInstallment)
                views.setTextViewText(R.id.widgetMetaLine, installmentMeta)
                views.setTextViewText(R.id.widgetUpdatedAt, updatedAt)
                views.setOnClickPendingIntent(R.id.widgetRoot, pendingIntent)
                appWidgetManager.updateAppWidget(widgetId, views)
            }
        }
    }
}
