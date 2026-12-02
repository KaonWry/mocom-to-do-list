package com.kolormeledak.mocom_to_do_list.blocker

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build

object DeadlineScheduler {
    private const val REQUEST_CODE = 4207

    fun schedule(context: Context, nextDeadlineMillis: Long?) {
        val appContext = context.applicationContext
        BlockerStorage.setNextDeadlineMillis(appContext, nextDeadlineMillis)

        val alarmManager = appContext.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(appContext, DeadlineAlarmReceiver::class.java)
        val pendingIntent = PendingIntent.getBroadcast(
            appContext,
            REQUEST_CODE,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        alarmManager.cancel(pendingIntent)

        if (nextDeadlineMillis == null || nextDeadlineMillis <= 0L) {
            return
        }

        val triggerAt = maxOf(nextDeadlineMillis, System.currentTimeMillis() + 1000L)
        val canExact = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            alarmManager.canScheduleExactAlarms()
        } else {
            true
        }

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
}

class DeadlineAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (BlockerStorage.getBlockedPackages(context).isNotEmpty()) {
            BlockerStorage.setAppsLocked(context, true)
        }
        BlockerStorage.setNextDeadlineMillis(context, null)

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
        } else {
            DeadlineScheduler.schedule(context, nextDeadline)
        }
    }
}
