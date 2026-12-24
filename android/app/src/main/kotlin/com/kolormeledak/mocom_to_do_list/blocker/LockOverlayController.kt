package com.kolormeledak.mocom_to_do_list.blocker

import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.TypedValue
import android.view.Gravity
import android.view.KeyEvent
import android.view.View
import android.view.WindowManager
import android.view.animation.DecelerateInterpolator
import android.widget.Button
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import com.kolormeledak.mocom_to_do_list.MainActivity

object LockOverlayController {
    private val mainHandler = Handler(Looper.getMainLooper())
    private var overlayView: View? = null
    private var currentAppLabel: String? = null

    @Volatile
    var isMainActivityResumed: Boolean = false

    private class BlockerOverlayLayout(context: Context) : FrameLayout(context)

    fun show(context: Context, blockedAppLabel: String, blockedPackage: String = "") {
        val appContext = context.applicationContext
        mainHandler.post {
            if (isMainActivityResumed) return@post
            if (!Settings.canDrawOverlays(appContext)) return@post
            if (overlayView != null && currentAppLabel == blockedAppLabel) return@post

            removeOverlayInternal(appContext)
            val windowManager =
                appContext.getSystemService(Context.WINDOW_SERVICE) as WindowManager

            val view = buildOverlayView(appContext, blockedAppLabel, blockedPackage)
            val layoutType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            } else {
                @Suppress("DEPRECATION")
                WindowManager.LayoutParams.TYPE_PHONE
            }

            val params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.MATCH_PARENT,
                layoutType,
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                    WindowManager.LayoutParams.FLAG_ALT_FOCUSABLE_IM,
                PixelFormat.OPAQUE,
            ).apply {
                gravity = Gravity.CENTER
            }

            try {
                windowManager.addView(view, params)
                overlayView = view
                currentAppLabel = blockedAppLabel
            } catch (_: Exception) {
                overlayView = null
                currentAppLabel = null
            }
        }
    }

    fun hide(context: Context) {
        val appContext = context.applicationContext
        mainHandler.post {
            removeOverlayInternal(appContext)
        }
    }

    private fun removeOverlayInternal(appContext: Context) {
        val view = overlayView ?: return
        val windowManager =
            appContext.getSystemService(Context.WINDOW_SERVICE) as WindowManager
        try {
            windowManager.removeViewImmediate(view)
        } catch (_: Exception) {
            try {
                windowManager.removeView(view)
            } catch (_: Exception) {
            }
        } finally {
            overlayView = null
            currentAppLabel = null
        }
    }

    private fun dp(context: Context, value: Int): Int {
        return TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_DIP,
            value.toFloat(),
            context.resources.displayMetrics,
        ).toInt()
    }

    private fun buildOverlayView(
        context: Context,
        blockedAppLabel: String,
        blockedPackage: String,
    ): View {
        val sphinx = BlockerStorage.getSphinxQuestion(context)
        val failedTitles = BlockerStorage.getFailedQuestTitles(context)

        val root = BlockerOverlayLayout(context).apply {
            setBackgroundColor(Color.parseColor("#FFF7F5F0"))
            isFocusableInTouchMode = true
            requestFocus()
            setOnKeyListener { _, keyCode, event ->
                if (keyCode == KeyEvent.KEYCODE_BACK && event.action == KeyEvent.ACTION_UP) {
                    goHome(context)
                    true
                } else {
                    true
                }
            }
        }

        val scrollView = ScrollView(context).apply {
            isFillViewport = true
            overScrollMode = View.OVER_SCROLL_NEVER
        }

        val scrollContainer = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(dp(context, 20), dp(context, 28), dp(context, 20), dp(context, 28))
        }

        val card = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(dp(context, 20), dp(context, 24), dp(context, 20), dp(context, 20))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#FFFFFFFF"))
                cornerRadius = dp(context, 24).toFloat()
                setStroke(dp(context, 2), Color.parseColor("#FFDDE1FF"))
            }
            elevation = dp(context, 8).toFloat()
            alpha = 0f
            translationY = dp(context, 28).toFloat()
        }

        val badge = TextView(context).apply {
            text = "UJIAN SPHINX PENJAGA GERBANG"
            setTextColor(Color.parseColor("#FF6E58C9"))
            textSize = 10.5f
            typeface = Typeface.DEFAULT_BOLD
            setPadding(dp(context, 12), dp(context, 6), dp(context, 12), dp(context, 6))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#FFEDE4FF"))
                cornerRadius = dp(context, 99).toFloat()
                setStroke(dp(context, 1), Color.parseColor("#FFD8CCFF"))
            }
        }

        val title = TextView(context).apply {
            text = "$blockedAppLabel Terkunci!"
            setTextColor(Color.parseColor("#FF4A5568"))
            textSize = 21f
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
            setPadding(0, dp(context, 14), 0, dp(context, 6))
        }

        val reasonText = if (failedTitles.isNotEmpty()) {
            "Quest gagal: ${failedTitles.take(2).joinToString(", ")}\n"
        } else {
            ""
        }

        val subtitle = TextView(context).apply {
            text =
                "${reasonText}Jawab teka-teki Sphinx untuk akses darurat 2 menit, atau buka Quest Rush untuk menuntaskan quest."
            setTextColor(Color.parseColor("#FF5D6B7D"))
            textSize = 12.5f
            gravity = Gravity.CENTER
            setLineSpacing(dp(context, 3).toFloat(), 1f)
            setPadding(0, 0, 0, dp(context, 14))
        }

        val riddleBox = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(context, 14), dp(context, 14), dp(context, 14), dp(context, 14))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#FFF7F5F0"))
                cornerRadius = dp(context, 16).toFloat()
                setStroke(dp(context, 1), Color.parseColor("#FFEFECE6"))
            }
        }

        val introView = TextView(context).apply {
            text = "\"${sphinx.riddleIntro}\""
            setTextColor(Color.parseColor("#FF7C63D6"))
            textSize = 12f
            setTypeface(null, Typeface.ITALIC)
            setLineSpacing(dp(context, 3).toFloat(), 1f)
            setPadding(0, 0, 0, dp(context, 8))
        }

        val questionView = TextView(context).apply {
            text = sphinx.question
            setTextColor(Color.parseColor("#FF4A5568"))
            textSize = 14.5f
            typeface = Typeface.DEFAULT_BOLD
            setLineSpacing(dp(context, 3).toFloat(), 1f)
        }

        riddleBox.addView(introView)
        riddleBox.addView(questionView)

        val feedbackText = TextView(context).apply {
            visibility = View.GONE
            textSize = 12f
            setLineSpacing(dp(context, 3).toFloat(), 1f)
            setPadding(dp(context, 12), dp(context, 10), dp(context, 12), dp(context, 10))
        }

        val tempUnlockButton = Button(context).apply {
            visibility = View.GONE
            text = "Masuk ke $blockedAppLabel (2 Menit)"
            isAllCaps = false
            setTextColor(Color.WHITE)
            textSize = 14f
            typeface = Typeface.DEFAULT_BOLD
            setPadding(dp(context, 16), dp(context, 13), dp(context, 16), dp(context, 13))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#FF30685A"))
                cornerRadius = dp(context, 14).toFloat()
            }
            setOnClickListener {
                if (blockedPackage.isNotEmpty()) {
                    BlockerStorage.setTemporaryUnlock(context, blockedPackage, 120_000L)
                }
                hide(context)
            }
        }

        val optionButtons = mutableListOf<Button>()
        var hasAnswered = false

        val optionsContainer = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(0, dp(context, 12), 0, dp(context, 6))
        }

        sphinx.options.forEachIndexed { idx, optionText ->
            val label = ('A' + idx)
            val optBtn = Button(context).apply {
                text = "$label. $optionText"
                isAllCaps = false
                gravity = Gravity.START or Gravity.CENTER_VERTICAL
                setTextColor(Color.parseColor("#FF4A5568"))
                textSize = 13f
                typeface = Typeface.DEFAULT_BOLD
                setPadding(dp(context, 14), dp(context, 12), dp(context, 14), dp(context, 12))
                background = GradientDrawable().apply {
                    setColor(Color.parseColor("#FFF7F5F0"))
                    cornerRadius = dp(context, 14).toFloat()
                    setStroke(dp(context, 1), Color.parseColor("#FFDDD9E6"))
                }
                setOnClickListener {
                    if (hasAnswered) return@setOnClickListener
                    hasAnswered = true

                    optionButtons.forEachIndexed { bIdx, btn ->
                        btn.isEnabled = false
                        when {
                            bIdx == sphinx.correctIndex -> {
                                btn.setTextColor(Color.parseColor("#FF145043"))
                                btn.background = GradientDrawable().apply {
                                    setColor(Color.parseColor("#FFB2EBDA"))
                                    cornerRadius = dp(context, 14).toFloat()
                                    setStroke(dp(context, 2), Color.parseColor("#FF30685A"))
                                }
                            }
                            bIdx == idx -> {
                                btn.setTextColor(Color.parseColor("#FF93000A"))
                                btn.background = GradientDrawable().apply {
                                    setColor(Color.parseColor("#FFFFDAD6"))
                                    cornerRadius = dp(context, 14).toFloat()
                                    setStroke(dp(context, 2), Color.parseColor("#FFBA1A1A"))
                                }
                            }
                            else -> {
                                btn.alpha = 0.5f
                            }
                        }
                    }

                    val isCorrect = idx == sphinx.correctIndex
                    feedbackText.visibility = View.VISIBLE
                    if (isCorrect) {
                        feedbackText.text =
                            "Benar! Gerbang terbuka sementara (2 menit).\n${sphinx.explanation}"
                        feedbackText.setTextColor(Color.parseColor("#FF145043"))
                        feedbackText.background = GradientDrawable().apply {
                            setColor(Color.parseColor("#FFB2EBDA"))
                            cornerRadius = dp(context, 14).toFloat()
                            setStroke(dp(context, 1), Color.parseColor("#FF30685A"))
                        }
                        if (blockedPackage.isNotEmpty()) {
                            tempUnlockButton.visibility = View.VISIBLE
                        }
                    } else {
                        feedbackText.text =
                            "Jawaban Salah! Gerbang tetap terkunci.\n${sphinx.explanation}"
                        feedbackText.setTextColor(Color.parseColor("#FF93000A"))
                        feedbackText.background = GradientDrawable().apply {
                            setColor(Color.parseColor("#FFFFDAD6"))
                            cornerRadius = dp(context, 14).toFloat()
                            setStroke(dp(context, 1), Color.parseColor("#FFBA1A1A"))
                        }
                    }
                }
            }

            val optParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            ).apply {
                bottomMargin = dp(context, 8)
            }
            optionButtons.add(optBtn)
            optionsContainer.addView(optBtn, optParams)
        }

        val openQuestRushButton = Button(context).apply {
            text = "Buka Quest Rush & Selesaikan Quest"
            isAllCaps = false
            setTextColor(Color.WHITE)
            textSize = 13.5f
            typeface = Typeface.DEFAULT_BOLD
            setPadding(dp(context, 16), dp(context, 13), dp(context, 16), dp(context, 13))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#FF4B5895"))
                cornerRadius = dp(context, 14).toFloat()
            }
            setOnClickListener {
                val launchIntent = Intent(context, MainActivity::class.java).apply {
                    addFlags(
                        Intent.FLAG_ACTIVITY_NEW_TASK or
                            Intent.FLAG_ACTIVITY_SINGLE_TOP or
                            Intent.FLAG_ACTIVITY_CLEAR_TOP,
                    )
                }
                hide(context)
                context.startActivity(launchIntent)
            }
        }

        val homeButton = Button(context).apply {
            text = "Kembali ke Beranda"
            isAllCaps = false
            setTextColor(Color.parseColor("#FF5D6B7D"))
            textSize = 13f
            setPadding(dp(context, 16), dp(context, 11), dp(context, 16), dp(context, 11))
            background = GradientDrawable().apply {
                setColor(Color.TRANSPARENT)
                cornerRadius = dp(context, 14).toFloat()
                setStroke(dp(context, 1), Color.parseColor("#FFC6C5D1"))
            }
            setOnClickListener {
                goHome(context)
            }
        }

        val fullWidthParams = LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT,
        )

        val spacedFullWidthParams = LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT,
        ).apply {
            bottomMargin = dp(context, 8)
        }

        card.addView(badge)
        card.addView(title)
        card.addView(subtitle)
        card.addView(riddleBox, fullWidthParams)
        card.addView(optionsContainer, fullWidthParams)
        card.addView(feedbackText, spacedFullWidthParams)
        card.addView(tempUnlockButton, spacedFullWidthParams)
        card.addView(openQuestRushButton, spacedFullWidthParams)
        card.addView(homeButton, fullWidthParams)

        scrollContainer.addView(card, fullWidthParams)
        scrollView.addView(
            scrollContainer,
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT,
            ),
        )
        root.addView(
            scrollView,
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT,
            ),
        )

        card.animate()
            .alpha(1f)
            .translationY(0f)
            .setDuration(300L)
            .setInterpolator(DecelerateInterpolator())
            .start()

        return root
    }

    private fun goHome(context: Context) {
        val homeIntent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        hide(context)
        context.startActivity(homeIntent)
    }
}
