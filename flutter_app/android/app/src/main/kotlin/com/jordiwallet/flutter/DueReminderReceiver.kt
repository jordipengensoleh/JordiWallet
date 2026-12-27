package com.jordiwallet.flutter

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build

class DueReminderReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra(EXTRA_ID, 1001)
        val title = intent.getStringExtra(EXTRA_TITLE) ?: "Pengingat Tagihan"
        val body = intent.getStringExtra(EXTRA_BODY) ?: "Ada cicilan atau tagihan yang belum dibayar bulan ini."

        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        ensureChannel(nm)

        val launchIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val contentPi = PendingIntent.getActivity(
            context,
            id,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            android.app.Notification.Builder(context, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            android.app.Notification.Builder(context)
        }

        val notification = builder
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(android.app.Notification.BigTextStyle().bigText(body))
            .setAutoCancel(true)
            .setContentIntent(contentPi)
            .build()

        try {
            nm.notify(id, notification)
        } catch (_: SecurityException) {
            // Notification permission not granted on Android 13+; ignore safely.
        }
    }

    companion object {
        const val CHANNEL_ID = "jordi_due_reminders"
        const val PREFS_NAME = "jordi_due_reminders_prefs"
        const val KEY_IDS = "scheduled_ids"
        const val EXTRA_ID = "reminder_id"
        const val EXTRA_TITLE = "reminder_title"
        const val EXTRA_BODY = "reminder_body"

        private fun ensureChannel(nm: NotificationManager) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val existing = nm.getNotificationChannel(CHANNEL_ID)
                if (existing == null) {
                    val ch = NotificationChannel(
                        CHANNEL_ID,
                        "Pengingat Cicilan & Tagihan",
                        NotificationManager.IMPORTANCE_HIGH
                    ).apply {
                        description = "Notifikasi H-3 dan hari jatuh tempo untuk cicilan serta tagihan bulanan."
                    }
                    nm.createNotificationChannel(ch)
                }
            }
        }

        fun syncReminders(context: Context, reminders: List<Map<*, *>>) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

            // Cancel previously scheduled alarms so paid/deleted items never notify
            val prevIds = prefs.getStringSet(KEY_IDS, emptySet()) ?: emptySet()
            for (rawId in prevIds) {
                val id = rawId.toIntOrNull() ?: continue
                val cancelIntent = Intent(context, DueReminderReceiver::class.java)
                val pi = PendingIntent.getBroadcast(
                    context,
                    id,
                    cancelIntent,
                    PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
                )
                if (pi != null) {
                    alarmManager.cancel(pi)
                    pi.cancel()
                }
            }

            val nextIds = mutableSetOf<String>()
            val now = System.currentTimeMillis()
            for (item in reminders) {
                val id = (item["id"] as? Number)?.toInt() ?: continue
                val triggerAt = (item["triggerAtMillis"] as? Number)?.toLong() ?: continue
                if (triggerAt <= now) continue
                val title = item["title"]?.toString() ?: "Pengingat Tagihan"
                val body = item["body"]?.toString() ?: ""

                val intent = Intent(context, DueReminderReceiver::class.java).apply {
                    putExtra(EXTRA_ID, id)
                    putExtra(EXTRA_TITLE, title)
                    putExtra(EXTRA_BODY, body)
                }
                val pi = PendingIntent.getBroadcast(
                    context,
                    id,
                    intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                } else {
                    alarmManager.set(AlarmManager.RTC_WAKEUP, triggerAt, pi)
                }
                nextIds.add(id.toString())
            }

            prefs.edit().putStringSet(KEY_IDS, nextIds).apply()
        }
    }
}
