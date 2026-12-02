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
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import com.kolormeledak.mocom_to_do_list.MainActivity

object LockOverlayController {
    private val mainHandler = Handler(Looper.getMainLooper())
    private var overlayView: View? = null
    private var currentAppLabel: String? = null

    @Volatile
    var isMainActivityResumed: Boolean = false

    private class BlockerOverlayLayout(context: Context) : LinearLayout(context)

    fun show(context: Context, blockedAppLabel: String) {
        val appContext = context.applicationContext
        mainHandler.post {
            if (isMainActivityResumed) return@post
            if (!Settings.canDrawOverlays(appContext)) return@post
            if (overlayView != null && currentAppLabel == blockedAppLabel) return@post

            removeOverlayInternal(appContext)
            val windowManager =
                appContext.getSystemService(Context.WINDOW_SERVICE) as WindowManager

            val view = buildOverlayView(appContext, blockedAppLabel)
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

    private fun buildOverlayView(context: Context, blockedAppLabel: String): View {
        val root = BlockerOverlayLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#FF11131A"))
            setPadding(dp(context, 24), dp(context, 32), dp(context, 24), dp(context, 32))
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

        val card = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(dp(context, 24), dp(context, 28), dp(context, 24), dp(context, 24))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#FF1C202B"))
                cornerRadius = dp(context, 20).toFloat()
                setStroke(dp(context, 2), Color.parseColor("#FFE63946"))
            }
        }

        val badge = TextView(context).apply {
            text = "AKSES DISITA SEBAGAI SANDERA"
            setTextColor(Color.parseColor("#FFE63946"))
            textSize = 11f
            typeface = Typeface.DEFAULT_BOLD
            setPadding(dp(context, 12), dp(context, 6), dp(context, 12), dp(context, 6))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#26E63946"))
                cornerRadius = dp(context, 99).toFloat()
            }
        }

        val title = TextView(context).apply {
            text = "$blockedAppLabel Terkunci!"
            setTextColor(Color.WHITE)
            textSize = 22f
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
            setPadding(0, dp(context, 18), 0, dp(context, 10))
        }

        val failedTitles = BlockerStorage.getFailedQuestTitles(context)
        val reasonSuffix = if (failedTitles.isNotEmpty()) {
            "\n\nQuest gagal: ${failedTitles.take(2).joinToString(", ")}"
        } else {
            ""
        }

        val subtitle = TextView(context).apply {
            text =
                "Kamu melewati tenggat waktu quest di Quest Rush. Selesaikan 1 quest aktif untuk membuka kunci semua aplikasi sandera.$reasonSuffix"
            setTextColor(Color.parseColor("#B3FFFFFF"))
            textSize = 14f
            gravity = Gravity.CENTER
            setLineSpacing(dp(context, 4).toFloat(), 1f)
            setPadding(0, 0, 0, dp(context, 24))
        }

        val openQuestRushButton = Button(context).apply {
            text = "Buka Quest Rush & Selesaikan Quest"
            isAllCaps = false
            setTextColor(Color.BLACK)
            textSize = 14f
            typeface = Typeface.DEFAULT_BOLD
            setPadding(dp(context, 16), dp(context, 14), dp(context, 16), dp(context, 14))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#FFFFB703"))
                cornerRadius = dp(context, 12).toFloat()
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
            setTextColor(Color.parseColor("#B3FFFFFF"))
            textSize = 13f
            setPadding(dp(context, 16), dp(context, 12), dp(context, 16), dp(context, 12))
            background = GradientDrawable().apply {
                setColor(Color.TRANSPARENT)
                cornerRadius = dp(context, 12).toFloat()
                setStroke(dp(context, 1), Color.parseColor("#40FFFFFF"))
            }
            setOnClickListener {
                goHome(context)
            }
        }

        val primaryParams = LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT,
        ).apply {
            bottomMargin = dp(context, 10)
        }

        val secondaryParams = LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT,
        )

        card.addView(badge)
        card.addView(title)
        card.addView(subtitle)
        card.addView(openQuestRushButton, primaryParams)
        card.addView(homeButton, secondaryParams)

        val cardParams = LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT,
        )
        root.addView(card, cardParams)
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
