package com.kolormeledak.mocom_to_do_list.blocker

import android.content.Context
import android.content.SharedPreferences
import org.json.JSONObject
import kotlin.random.Random

data class SphinxQuestion(
    val riddleIntro: String,
    val question: String,
    val options: List<String>,
    val correctIndex: Int,
    val explanation: String,
)

object BlockerStorage {
    private const val PREFS_NAME = "app_blocker_prefs"
    private const val FLUTTER_PREFS_NAME = "FlutterSharedPreferences"
    private const val KEY_CACHED_SPHINX_QUESTION = "flutter.cached_sphinx_question"
    private const val KEY_BLOCKED_PACKAGES = "blocked_packages"
    private const val KEY_IS_APPS_LOCKED = "is_apps_locked"
    private const val KEY_NEXT_DEADLINE_MILLIS = "next_deadline_millis"
    private const val KEY_NEXT_DEADLINE_TITLE = "next_deadline_title"
    private const val KEY_FAILED_QUEST_TITLES = "failed_quest_titles"
    private const val KEY_TEMP_UNLOCK_PREFIX = "temp_unlock_"

    private val fallbackQuestions = listOf(
        SphinxQuestion(
            riddleIntro = "Sebelum gerbang ini terbuka, jawablah ujian tentang benda langit yang menyinari duniamu...",
            question = "Planet manakah di Tata Surya yang dikenal sebagai Planet Merah?",
            options = listOf("Venus", "Mars", "Jupiter", "Saturnus"),
            correctIndex = 1,
            explanation = "Mars dijuluki Planet Merah karena kandungan besi oksida di permukaannya.",
        ),
        SphinxQuestion(
            riddleIntro = "Batu-batu kuno ini hanya tunduk pada pikiran yang tajam akan logika dan angka...",
            question = "Jika sebuah deret angka adalah 2, 6, 12, 20, 30, berapakah angka berikutnya?",
            options = listOf("38", "40", "42", "44"),
            correctIndex = 2,
            explanation = "Selisih antar angka bertambah 2 setiap langkahnya (+4, +6, +8, +10, +12), jadi 30 + 12 = 42.",
        ),
        SphinxQuestion(
            riddleIntro = "Di balik gerbang pengetahuan digital, terdapat bahasa dasar para mesin. Apa jawabanmu?",
            question = "Dalam sistem bilangan biner komputer, 1 byte terdiri dari berapa bit?",
            options = listOf("4 bit", "8 bit", "16 bit", "32 bit"),
            correctIndex = 1,
            explanation = "Secara standar internasional, 1 byte setara dengan 8 bit.",
        ),
    )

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
        val sharedPrefs = prefs(context)
        val editor = sharedPrefs.edit().putBoolean(KEY_IS_APPS_LOCKED, locked)
        if (locked) {
            if (failedTitles.isNotEmpty()) {
                val existing = getFailedQuestTitles(context).toMutableSet()
                existing.addAll(failedTitles.filter { it.isNotBlank() })
                editor.putStringSet(KEY_FAILED_QUEST_TITLES, existing)
            }
        } else {
            editor.remove(KEY_FAILED_QUEST_TITLES)
            for (key in sharedPrefs.all.keys) {
                if (key.startsWith(KEY_TEMP_UNLOCK_PREFIX)) {
                    editor.remove(key)
                }
            }
        }
        editor.apply()
    }

    fun setTemporaryUnlock(context: Context, packageName: String, durationMillis: Long = 120_000L) {
        if (packageName.isBlank()) return
        val until = System.currentTimeMillis() + durationMillis
        prefs(context).edit().putLong("$KEY_TEMP_UNLOCK_PREFIX$packageName", until).apply()
    }

    fun isTemporarilyUnlocked(context: Context, packageName: String): Boolean {
        if (packageName.isBlank()) return false
        val until = prefs(context).getLong("$KEY_TEMP_UNLOCK_PREFIX$packageName", 0L)
        return until > System.currentTimeMillis()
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

    fun getNextDeadlineTitle(context: Context): String {
        return prefs(context).getString(KEY_NEXT_DEADLINE_TITLE, "") ?: ""
    }

    fun setNextDeadlineTitle(context: Context, title: String) {
        prefs(context).edit().putString(KEY_NEXT_DEADLINE_TITLE, title).apply()
    }

    fun getSphinxQuestion(context: Context): SphinxQuestion {
        try {
            val flutterPrefs = context.applicationContext.getSharedPreferences(
                FLUTTER_PREFS_NAME,
                Context.MODE_PRIVATE,
            )
            val rawJson = flutterPrefs.getString(KEY_CACHED_SPHINX_QUESTION, null)
            if (!rawJson.isNullOrBlank()) {
                val obj = JSONObject(rawJson)
                val intro = obj.optString("riddle_intro").trim()
                val question = obj.optString("question").trim()
                val optionsArray = obj.optJSONArray("options")
                val correctIndex = obj.optInt("correct_index", -1)
                val explanation = obj.optString("explanation").trim()

                if (intro.isNotEmpty() &&
                    question.isNotEmpty() &&
                    optionsArray != null &&
                    optionsArray.length() == 4 &&
                    correctIndex in 0..3 &&
                    explanation.isNotEmpty()
                ) {
                    val options = List(4) { i -> optionsArray.optString(i).trim() }
                    if (options.all { it.isNotEmpty() }) {
                        return SphinxQuestion(
                            riddleIntro = intro,
                            question = question,
                            options = options,
                            correctIndex = correctIndex,
                            explanation = explanation,
                        )
                    }
                }
            }
        } catch (_: Exception) {
            // Fallback to hardcoded offline riddle
        }
        return fallbackQuestions[Random.nextInt(fallbackQuestions.size)]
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
