package com.kolormeledak.mocom_to_do_list.blocker

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Color
import android.os.Build
import com.kolormeledak.mocom_to_do_list.MainActivity

object DeadlineScheduler {
    private const val REQUEST_CODE = 4207
    private const val REMINDER_REQUEST_CODE = 4208
    private const val REMINDER_LEAD_MS = 10 * 60 * 1000L
    private const val CHANNEL_ID = "quest_deadlines"
    private const val CHANNEL_NAME = "Quest Reminders"
    private const val NOTIFICATION_ID = 5201

    fun schedule(context: Context, nextDeadlineMillis: Long?, title: String = "") {
        val appContext = context.applicationContext
        BlockerStorage.setNextDeadlineMillis(appContext, nextDeadlineMillis)
        BlockerStorage.setNextDeadlineTitle(appContext, title)

        val alarmManager = appContext.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val lockIntent = Intent(appContext, DeadlineAlarmReceiver::class.java)
        val lockPendingIntent = PendingIntent.getBroadcast(
            appContext,
            REQUEST_CODE,
            lockIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val reminderIntent = Intent(appContext, QuestReminderReceiver::class.java)
        val reminderPendingIntent = PendingIntent.getBroadcast(
            appContext,
            REMINDER_REQUEST_CODE,
            reminderIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        alarmManager.cancel(lockPendingIntent)
        alarmManager.cancel(reminderPendingIntent)

        if (nextDeadlineMillis == null || nextDeadlineMillis <= 0L) {
            return
        }

        val now = System.currentTimeMillis()
        val canExact = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            alarmManager.canScheduleExactAlarms()
        } else {
            true
        }

        val triggerAt = maxOf(nextDeadlineMillis, now + 1000L)
        scheduleAlarm(alarmManager, canExact, triggerAt, lockPendingIntent)

        // Reminder fires 10 minutes before the deadline (or almost right away
        // when the quest is created with less than 10 minutes left).
        val reminderAt = nextDeadlineMillis - REMINDER_LEAD_MS
        if (reminderAt > now + 1000L) {
            scheduleAlarm(alarmManager, canExact, reminderAt, reminderPendingIntent)
        } else if (nextDeadlineMillis > now + 2000L) {
            scheduleAlarm(alarmManager, canExact, now + 1500L, reminderPendingIntent)
        }
    }

    private fun scheduleAlarm(
        alarmManager: AlarmManager,
        canExact: Boolean,
        triggerAt: Long,
        pendingIntent: PendingIntent,
    ) {
        if (canExact) {
            alarmManager.setExactAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                triggerAt,
                pendingIntent,
            )
        } else {
            alarmManager.setAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                triggerAt,
                pendingIntent,
            )
        }
    }

    fun showQuestNotification(context: Context, title: String, body: String) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            context.checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return
        }

        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                CHANNEL_NAME,
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                description = "Reminder when a quest is almost due or has expired."
                enableVibration(true)
            }
            manager.createNotificationChannel(channel)
        }

        val openIntent = Intent(context, MainActivity::class.java).apply {
            addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP,
            )
        }
        val contentIntent = PendingIntent.getActivity(
            context,
            0,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        val notification = builder
            .setSmallIcon(android.R.drawable.ic_popup_reminder)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setColor(Color.parseColor("#4B5895"))
            .setAutoCancel(true)
            .setContentIntent(contentIntent)
            .build()

        try {
            manager.notify(NOTIFICATION_ID, notification)
        } catch (_: SecurityException) {
            // Notification permission can be revoked; ignore silently.
        }
    }
}

class DeadlineAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val title = BlockerStorage.getNextDeadlineTitle(context)
        if (BlockerStorage.getBlockedPackages(context).isNotEmpty()) {
            BlockerStorage.setAppsLocked(context, true)
            DeadlineScheduler.showQuestNotification(
                context,
                "Waktu habis!",
                "\"${title.ifBlank { "Quest" }}\" melewati tenggat. Selesaikan quest untuk membuka kunci aplikasi.",
            )
        }
        BlockerStorage.setNextDeadlineMillis(context, null)
        BlockerStorage.setNextDeadlineTitle(context, "")

        val service = AppBlockerAccessibilityService.activeInstance
        if (service != null) {
            service.evaluateCurrentForeground()
        } else {
            val fgPkg = AppBlockerAccessibilityService.currentForegroundPackage
            if (fgPkg != null &&
                fgPkg != context.packageName &&
                BlockerStorage.isAppsLocked(context) &&
                BlockerStorage.getBlockedPackages(context).contains(fgPkg) &&
                !BlockerStorage.isTemporarilyUnlocked(context, fgPkg)
            ) {
                val label = try {
                    val info = context.packageManager.getApplicationInfo(fgPkg, 0)
                    context.packageManager.getApplicationLabel(info).toString()
                } catch (_: PackageManager.NameNotFoundException) {
                    fgPkg
                }
                LockOverlayController.show(context, label, fgPkg)
            }
        }
    }
}

class QuestReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val deadline = BlockerStorage.getNextDeadlineMillis(context)
        if (deadline <= 0L) return
        val now = System.currentTimeMillis()
        if (now > deadline) return

        val title = BlockerStorage.getNextDeadlineTitle(context).ifBlank { "Quest" }
        val minutesLeft = ((deadline - now) / 60000L).coerceAtLeast(1L)
        val body = if (minutesLeft >= 10) {
            "\"$title\" jatuh tempo dalam $minutesLeft menit."
        } else {
            "\"$title\" jatuh tempo dalam $minutesLeft menit! Selesaikan sekarang sebelum aplikasi sandera terkunci."
        }
        DeadlineScheduler.showQuestNotification(
            context,
            "Quest hampir jatuh tempo!",
            body,
        )
    }
}

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action != Intent.ACTION_BOOT_COMPLETED) return

        val nextDeadline = BlockerStorage.getNextDeadlineMillis(context)
        if (nextDeadline <= 0L) return

        if (System.currentTimeMillis() >= nextDeadline) {
            if (BlockerStorage.getBlockedPackages(context).isNotEmpty()) {
                BlockerStorage.setAppsLocked(context, true)
            }
            BlockerStorage.setNextDeadlineMillis(context, null)
            BlockerStorage.setNextDeadlineTitle(context, "")
        } else {
            DeadlineScheduler.schedule(
                context,
                nextDeadline,
                BlockerStorage.getNextDeadlineTitle(context),
            )
        }
    }
}
