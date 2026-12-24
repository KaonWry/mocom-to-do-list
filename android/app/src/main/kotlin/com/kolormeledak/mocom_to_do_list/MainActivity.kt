package com.kolormeledak.mocom_to_do_list

import android.Manifest
import android.app.AlarmManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.text.TextUtils
import com.kolormeledak.mocom_to_do_list.blocker.AppBlockerAccessibilityService
import com.kolormeledak.mocom_to_do_list.blocker.BlockerStorage
import com.kolormeledak.mocom_to_do_list.blocker.DeadlineScheduler
import com.kolormeledak.mocom_to_do_list.blocker.LockOverlayController
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.kolormeledak.mocom_to_do_list/app_blocker"
    }

    private val backgroundExecutor = Executors.newSingleThreadExecutor()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 9001)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getPermissionsStatus" -> {
                        result.success(getPermissionsStatusMap())
                    }
                    "openOverlaySettings" -> {
                        val intent = Intent(
                            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                            Uri.parse("package:$packageName"),
                        )
                        try {
                            startActivity(intent)
                        } catch (_: Exception) {
                            startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION))
                        }
                        result.success(true)
                    }
                    "openAccessibilitySettings" -> {
                        startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
                        result.success(true)
                    }
                    "openAppInfoSettings" -> {
                        val intent = Intent(
                            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                            Uri.parse("package:$packageName"),
                        )
                        startActivity(intent)
                        result.success(true)
                    }
                    "openExactAlarmSettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            val intent = Intent(
                                Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM,
                                Uri.parse("package:$packageName"),
                            )
                            try {
                                startActivity(intent)
                            } catch (_: Exception) {
                                startActivity(Intent(Settings.ACTION_SETTINGS))
                            }
                        }
                        result.success(true)
                    }
                    "getInstalledApps" -> {
                        backgroundExecutor.execute {
                            val apps = loadLaunchableApps()
                            runOnUiThread { result.success(apps) }
                        }
                    }
                    "getBlockedAppsInfo" -> {
                        backgroundExecutor.execute {
                            val blocked = BlockerStorage.getBlockedPackages(this)
                            val apps = loadAppsByPackages(blocked)
                            runOnUiThread { result.success(apps) }
                        }
                    }
                    "getBlockerState" -> {
                        BlockerStorage.checkAndTriggerMissedDeadline(this)
                        result.success(
                            mapOf(
                                "isAppsLocked" to BlockerStorage.isAppsLocked(this),
                                "blockedPackages" to BlockerStorage.getBlockedPackages(this).toList(),
                            ),
                        )
                    }
                    "setBlockedPackages" -> {
                        val packages = call.argument<List<String>>("packages") ?: emptyList()
                        val finalPackages = if (BlockerStorage.isAppsLocked(this)) {
                            // Anti-cheat: while locked, existing ransom apps cannot be removed.
                            (BlockerStorage.getBlockedPackages(this) + packages).toList()
                        } else {
                            packages
                        }
                        BlockerStorage.setBlockedPackages(this, finalPackages)
                        result.success(true)
                    }
                    "setAppsLocked" -> {
                        val locked = call.argument<Boolean>("locked") ?: false
                        val failedTitles = call.argument<List<String>>("failedTitles") ?: emptyList()
                        BlockerStorage.setAppsLocked(this, locked, failedTitles)
                        if (!locked) {
                            LockOverlayController.hide(this)
                        }
                        result.success(true)
                    }
                    "syncEarliestDeadline" -> {
                        val epochMillis = call.argument<Number>("epochMillis")?.toLong()
                        val title = call.argument<String>("title") ?: ""
                        DeadlineScheduler.schedule(this, epochMillis, title)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onResume() {
        super.onResume()
        LockOverlayController.isMainActivityResumed = true
        LockOverlayController.hide(this)
    }

    override fun onPause() {
        LockOverlayController.isMainActivityResumed = false
        super.onPause()
    }

    override fun onDestroy() {
        backgroundExecutor.shutdownNow()
        super.onDestroy()
    }

    private fun getPermissionsStatusMap(): Map<String, Boolean> {
        val hasOverlay = Settings.canDrawOverlays(this)
        val isAccessibility = isAccessibilityServiceEnabled()
        val canExactAlarm = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
            alarmManager.canScheduleExactAlarms()
        } else {
            true
        }
        return mapOf(
            "hasOverlayPermission" to hasOverlay,
            "isAccessibilityEnabled" to isAccessibility,
            "canScheduleExactAlarms" to canExactAlarm,
        )
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        val expectedComponent = ComponentName(this, AppBlockerAccessibilityService::class.java)
        val enabledServices = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES,
        ) ?: return false

        val splitter = TextUtils.SimpleStringSplitter(':')
        splitter.setString(enabledServices)
        while (splitter.hasNext()) {
            val componentNameString = splitter.next()
            val enabledComponent = ComponentName.unflattenFromString(componentNameString)
            if (enabledComponent == expectedComponent) {
                return true
            }
        }
        return false
    }

    private fun loadLaunchableApps(): List<Map<String, Any>> {
        val pm = packageManager
        val mainIntent = Intent(Intent.ACTION_MAIN, null).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }
        val resolveInfos = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.queryIntentActivities(mainIntent, PackageManager.ResolveInfoFlags.of(0L))
        } else {
            @Suppress("DEPRECATION")
            pm.queryIntentActivities(mainIntent, 0)
        }

        val seenPackages = HashSet<String>()
        val results = mutableListOf<Map<String, Any>>()

        for (info in resolveInfos) {
            val pkg = info.activityInfo?.packageName ?: continue
            if (pkg == packageName || !seenPackages.add(pkg)) continue

            val label = info.loadLabel(pm)?.toString()?.trim().takeUnless { it.isNullOrEmpty() } ?: pkg
            val iconBytes = drawableToPngBytes(info.loadIcon(pm))
            results.add(
                mapOf(
                    "packageName" to pkg,
                    "appName" to label,
                    "iconBytes" to iconBytes,
                ),
            )
        }

        results.sortBy { (it["appName"] as String).lowercase() }
        return results
    }

    private fun loadAppsByPackages(packages: Set<String>): List<Map<String, Any>> {
        val pm = packageManager
        val results = mutableListOf<Map<String, Any>>()
        for (pkg in packages) {
            try {
                val appInfo = pm.getApplicationInfo(pkg, 0)
                val label = pm.getApplicationLabel(appInfo).toString()
                val iconBytes = drawableToPngBytes(pm.getApplicationIcon(appInfo))
                results.add(
                    mapOf(
                        "packageName" to pkg,
                        "appName" to label,
                        "iconBytes" to iconBytes,
                    ),
                )
            } catch (_: PackageManager.NameNotFoundException) {
                // App may have been uninstalled; still allow displaying/removing it cleanly.
                results.add(
                    mapOf(
                        "packageName" to pkg,
                        "appName" to pkg,
                        "iconBytes" to ByteArray(0),
                    ),
                )
            }
        }
        results.sortBy { (it["appName"] as String).lowercase() }
        return results
    }

    private fun drawableToPngBytes(drawable: Drawable): ByteArray {
        val targetSize = 72
        val bitmap = if (drawable is BitmapDrawable && drawable.bitmap != null) {
            Bitmap.createScaledBitmap(drawable.bitmap, targetSize, targetSize, true)
        } else {
            val bmp = Bitmap.createBitmap(targetSize, targetSize, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(bmp)
            drawable.setBounds(0, 0, canvas.width, canvas.height)
            drawable.draw(canvas)
            bmp
        }
        val stream = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 85, stream)
        return stream.toByteArray()
    }
}
