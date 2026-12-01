package com.palmandmore.sisplatform

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log

/**
 * Local "come back" reminders. Scheduled with inexact alarms (no exact-alarm
 * permission needed); the receiver posts one notification that opens the game.
 * Everything is wrapped so a failure can never crash the app in the background.
 */
class ReminderReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        try {
            val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (!nm.areNotificationsEnabled()) return
            ensureChannel(context, nm)
            val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
                ?.apply { flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP } ?: return
            val open = PendingIntent.getActivity(context, 0, launch,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
            val builder = if (Build.VERSION.SDK_INT >= 26) android.app.Notification.Builder(context, CHANNEL)
                else @Suppress("DEPRECATION") android.app.Notification.Builder(context)
            val n = builder
                .setSmallIcon(R.drawable.sis_notif)
                .setContentTitle(intent.getStringExtra(EXTRA_TITLE) ?: "")
                .setContentText(intent.getStringExtra(EXTRA_BODY) ?: "")
                .setContentIntent(open)
                .setAutoCancel(true)
                .build()
            nm.notify(intent.getIntExtra(EXTRA_ID, 1), n)
        } catch (e: Throwable) {
            Log.w(TAG, "reminder failed", e)
        }
    }

    companion object {
        const val TAG = "SisReminder"
        const val CHANNEL = "sis_reminders"
        const val EXTRA_ID = "id"
        const val EXTRA_TITLE = "title"
        const val EXTRA_BODY = "body"
        private const val MAX_IDS = 4

        fun ensureChannel(context: Context, nm: NotificationManager) {
            if (Build.VERSION.SDK_INT >= 26 && nm.getNotificationChannel(CHANNEL) == null) {
                val name = context.getString(R.string.sis_reminder_channel)
                nm.createNotificationChannel(NotificationChannel(CHANNEL, name, NotificationManager.IMPORTANCE_DEFAULT))
            }
        }

        private fun pending(context: Context, id: Int, title: String?, body: String?, create: Boolean): PendingIntent? {
            val i = Intent(context, ReminderReceiver::class.java).setPackage(context.packageName)
            if (title != null) {
                i.putExtra(EXTRA_ID, id).putExtra(EXTRA_TITLE, title).putExtra(EXTRA_BODY, body ?: "")
            }
            val flags = PendingIntent.FLAG_IMMUTABLE or
                (if (create) PendingIntent.FLAG_UPDATE_CURRENT else PendingIntent.FLAG_NO_CREATE)
            return PendingIntent.getBroadcast(context, id, i, flags)
        }

        fun schedule(context: Context, id: Int, delaySec: Long, title: String, body: String) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val pi = pending(context, id, title, body, true) ?: return
            am.set(AlarmManager.RTC, System.currentTimeMillis() + delaySec * 1000L, pi)
        }

        fun cancelAll(context: Context) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            for (id in 1..MAX_IDS) {
                pending(context, id, null, null, false)?.let { am.cancel(it); it.cancel() }
            }
        }
    }
}
