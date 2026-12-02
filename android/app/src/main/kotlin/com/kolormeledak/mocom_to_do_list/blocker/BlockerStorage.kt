package com.kolormeledak.mocom_to_do_list.blocker

import android.content.Context
import android.content.SharedPreferences

object BlockerStorage {
    private const val PREFS_NAME = "app_blocker_prefs"
    private const val KEY_BLOCKED_PACKAGES = "blocked_packages"
    private const val KEY_IS_APPS_LOCKED = "is_apps_locked"
    private const val KEY_NEXT_DEADLINE_MILLIS = "next_deadline_millis"
    private const val KEY_FAILED_QUEST_TITLES = "failed_quest_titles"

    private fun prefs(context: Context): SharedPreferences {
        return context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    }

    fun getBlockedPackages(context: Context): Set<String> {
        val stored = prefs(context).getStringSet(KEY_BLOCKED_PACKAGES, emptySet())
        return stored?.toHashSet() ?: emptySet()
    }

    fun setBlockedPackages(context: Context, packages: List<String>) {
        val cleaned = packages.map { it.trim() }.filter { it.isNotEmpty() }.toHashSet()
        prefs(context).edit().putStringSet(KEY_BLOCKED_PACKAGES, cleaned).apply()
    }

    fun isAppsLocked(context: Context): Boolean {
        return prefs(context).getBoolean(KEY_IS_APPS_LOCKED, false)
    }

    fun setAppsLocked(context: Context, locked: Boolean, failedTitles: List<String> = emptyList()) {
        val editor = prefs(context).edit().putBoolean(KEY_IS_APPS_LOCKED, locked)
        if (locked) {
            if (failedTitles.isNotEmpty()) {
                val existing = getFailedQuestTitles(context).toMutableSet()
                existing.addAll(failedTitles.filter { it.isNotBlank() })
                editor.putStringSet(KEY_FAILED_QUEST_TITLES, existing)
            }
        } else {
            editor.remove(KEY_FAILED_QUEST_TITLES)
        }
        editor.apply()
    }

    fun getFailedQuestTitles(context: Context): Set<String> {
        val stored = prefs(context).getStringSet(KEY_FAILED_QUEST_TITLES, emptySet())
        return stored?.toHashSet() ?: emptySet()
    }

    fun getNextDeadlineMillis(context: Context): Long {
        return prefs(context).getLong(KEY_NEXT_DEADLINE_MILLIS, -1L)
    }

    fun setNextDeadlineMillis(context: Context, millis: Long?) {
        prefs(context).edit().putLong(KEY_NEXT_DEADLINE_MILLIS, millis ?: -1L).apply()
    }

    /**
     * Checks if a scheduled deadline has already passed while the Flutter UI was closed.
     * Locks apps automatically when ransom apps exist and clears the consumed deadline marker.
     */
    fun checkAndTriggerMissedDeadline(context: Context): Boolean {
        val nextDeadline = getNextDeadlineMillis(context)
        if (nextDeadline > 0L && System.currentTimeMillis() >= nextDeadline) {
            if (getBlockedPackages(context).isNotEmpty()) {
                setAppsLocked(context, true)
            }
            setNextDeadlineMillis(context, null)
            return true
        }
        return false
    }
}
