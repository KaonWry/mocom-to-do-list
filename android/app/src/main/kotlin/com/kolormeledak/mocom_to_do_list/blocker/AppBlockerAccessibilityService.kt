package com.kolormeledak.mocom_to_do_list.blocker

import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.content.pm.PackageManager
import android.view.accessibility.AccessibilityEvent
import android.view.inputmethod.InputMethodManager
import com.kolormeledak.mocom_to_do_list.MainActivity

class AppBlockerAccessibilityService : AccessibilityService() {

    companion object {
        @Volatile
        var currentForegroundPackage: String? = null
            private set

        @Volatile
        var activeInstance: AppBlockerAccessibilityService? = null
            private set
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        activeInstance = this
    }

    override fun onDestroy() {
        if (activeInstance === this) {
            activeInstance = null
        }
        LockOverlayController.hide(this)
        super.onDestroy()
    }

    override fun onInterrupt() {
        LockOverlayController.hide(this)
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null || event.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            return
        }

        val pkg = event.packageName?.toString()?.takeIf { it.isNotBlank() } ?: return
        if (isIgnoredTransientPackage(pkg)) {
            return
        }

        if (pkg == applicationContext.packageName) {
            val cls = event.className?.toString()
            if (cls == MainActivity::class.java.name || LockOverlayController.isMainActivityResumed) {
                currentForegroundPackage = pkg
                LockOverlayController.hide(this)
            }
            return
        }

        currentForegroundPackage = pkg

        BlockerStorage.checkAndTriggerMissedDeadline(this)

        if (BlockerStorage.isAppsLocked(this) &&
            BlockerStorage.getBlockedPackages(this).contains(pkg) &&
            !BlockerStorage.isTemporarilyUnlocked(this, pkg)
        ) {
            LockOverlayController.show(this, resolveAppName(pkg), pkg)
        } else {
            LockOverlayController.hide(this)
        }
    }

    fun evaluateCurrentForeground() {
        val pkg = currentForegroundPackage ?: return
        if (pkg == applicationContext.packageName) {
            LockOverlayController.hide(this)
            return
        }
        if (BlockerStorage.isAppsLocked(this) &&
            BlockerStorage.getBlockedPackages(this).contains(pkg) &&
            !BlockerStorage.isTemporarilyUnlocked(this, pkg)
        ) {
            LockOverlayController.show(this, resolveAppName(pkg), pkg)
        } else {
            LockOverlayController.hide(this)
        }
    }

    private fun isIgnoredTransientPackage(pkg: String): Boolean {
        if (pkg == "com.android.systemui") return true
        val imm = getSystemService(Context.INPUT_METHOD_SERVICE) as? InputMethodManager
        val imePackages = imm?.enabledInputMethodList?.map { it.packageName } ?: emptyList()
        return imePackages.contains(pkg)
    }

    private fun resolveAppName(pkg: String): String {
        return try {
            val appInfo = packageManager.getApplicationInfo(pkg, 0)
            packageManager.getApplicationLabel(appInfo).toString()
        } catch (_: PackageManager.NameNotFoundException) {
            pkg
        }
    }
}
