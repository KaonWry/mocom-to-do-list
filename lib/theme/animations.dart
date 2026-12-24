import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_theme.dart';

/// Widget tests pump frames until none are scheduled, so endless ambient
/// loops are paused there (real devices still get every idle animation).
final bool kTestEnvironment =
    !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

/// True when the platform asks for reduced motion. Idle loops stop and
/// entrance movement collapses to a plain fade.
bool reduceMotion(BuildContext context) {
  return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// Ambient motion allowed (not reduced motion, not a widget test).
bool motionEnabled(BuildContext context) {
  return !reduceMotion(context) && !kTestEnvironment;
}

/// Fades + slides a child in from below (staggered list entrances).
/// Curve: strong ease-out, 280ms, 30–80ms stagger between items.
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppDurations.surfaceEnter,
    this.offsetY = 16,
  });

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _opacity = CurvedAnimation(parent: _ctrl, curve: AppCurves.easeOut);
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: AppCurves.easeOut));

    if (widget.delay == Duration.zero) {
      _ctrl.forward();
    } else {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) _ctrl.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final noMotion = reduceMotion(context);
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: noMotion ? Offset.zero : _slide.value,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Subtle scale-down press feedback (100–160ms, ease-out).
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressedScale;
  final bool enableFeedback;

  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.95,
    this.enableFeedback = true,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  void _handleTap() {
    if (widget.enableFeedback) {
      HapticFeedback.selectionClick();
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _setPressed(true) : null,
      onTapUp: enabled ? (_) => _setPressed(false) : null,
      onTapCancel: enabled ? () => _setPressed(false) : null,
      onTap: widget.onTap == null ? null : _handleTap,
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _pressed && enabled ? widget.pressedScale : 1.0,
        duration: enabled
            ? AppDurations.press
            : Duration.zero,
        curve: AppCurves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Icon that pops (scale + slight tilt) when [trigger] changes. Use it for
/// icons that react to state changes: inventory counts, hits, crit, tabs.
class IconPop extends StatefulWidget {
  final Widget child;
  final int trigger;
  final double scale;
  final bool enabled;

  const IconPop({
    super.key,
    required this.child,
    this.trigger = 0,
    this.scale = 1.22,
    this.enabled = true,
  });

  @override
  State<IconPop> createState() => _IconPopState();
}

class _IconPopState extends State<IconPop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      value: 1,
    );
  }

  @override
  void didUpdateWidget(IconPop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && widget.trigger != oldWidget.trigger) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      child: widget.child,
      builder: (context, child) {
        if (!widget.enabled ||
            reduceMotion(context) ||
            _ctrl.status != AnimationStatus.forward) {
          return child!;
        }
        final t = _ctrl.value;
        final pop = math.sin(t * math.pi);
        return Transform.rotate(
          angle: pop * 0.14 * (t < 0.5 ? 1 : -1),
          child: Transform.scale(
            scale: 1 + (widget.scale - 1) * pop,
            child: child,
          ),
        );
      },
    );
  }
}

/// Primary call-to-action: press scale + haptic, icon nudge, optional pulse
/// and loading spinner. Used for Shop, Inventory, Sage and dialog actions so
/// every main action shares the same motion language.
class AnimatedCTA extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool loading;
  final bool expanded;
  final Color? background;
  final Color? foreground;
  final bool pulse;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Widget? leading;

  const AnimatedCTA({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.loading = false,
    this.expanded = false,
    this.background,
    this.foreground,
    this.pulse = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    this.radius = AppRadius.lg,
    this.leading,
  });

  @override
  State<AnimatedCTA> createState() => _AnimatedCTAState();
}

class _AnimatedCTAState extends State<AnimatedCTA>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    if (widget.pulse && widget.onTap != null && !kTestEnvironment) {
      _pulseCtrl.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(AnimatedCTA oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shouldPulse =
        widget.pulse && widget.onTap != null && !kTestEnvironment;
    if (shouldPulse && !_pulseCtrl.isAnimating) {
      _pulseCtrl.repeat(reverse: true);
    } else if (!shouldPulse && _pulseCtrl.isAnimating) {
      _pulseCtrl.stop();
      _pulseCtrl.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null && !widget.loading;
    final bg = widget.background ?? AppColors.primary;
    final fg = widget.foreground ?? AppColors.onPrimary;
    final noMotion = reduceMotion(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _setPressed(true) : null,
      onTapUp: enabled ? (_) => _setPressed(false) : null,
      onTapCancel: enabled ? () => _setPressed(false) : null,
      onTap: enabled
          ? () {
              if (!kTestEnvironment) HapticFeedback.selectionClick();
              widget.onTap?.call();
            }
          : null,
      child: AnimatedBuilder(
        animation: _pulseCtrl,
        builder: (context, _) {
          final pulse = widget.pulse && !noMotion ? _pulseCtrl.value : 0.0;
          return AnimatedScale(
            scale: _pressed ? 0.965 : 1.0,
            duration: AppDurations.press,
            curve: AppCurves.easeOut,
            child: AnimatedContainer(
              duration: AppDurations.micro,
              curve: AppCurves.easeOut,
              width: widget.expanded ? double.infinity : null,
              padding: widget.padding,
              decoration: BoxDecoration(
                color: enabled ? bg : bg.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(widget.radius),
                boxShadow: enabled
                    ? [
                        BoxShadow(
                          color: bg.withValues(alpha: 0.26 + 0.12 * pulse),
                          blurRadius: 18 + 6 * pulse,
                          offset: const Offset(0, 7),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize:
                    widget.expanded ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.loading)
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: fg,
                      ),
                    )
                  else if (widget.leading != null)
                    widget.leading!
                  else if (widget.icon != null)
                    AnimatedRotation(
                      turns: _pressed ? -0.045 : 0,
                      duration: AppDurations.micro,
                      curve: AppCurves.easeOut,
                      child: Icon(widget.icon, size: 18, color: fg),
                    ),
                  if ((widget.loading ||
                          widget.icon != null ||
                          widget.leading != null) &&
                      widget.label.isNotEmpty)
                    const SizedBox(width: 8),
                  Flexible(
                    child: AnimatedSlide(
                      offset: _pressed
                          ? const Offset(0, 0.06)
                          : Offset.zero,
                      duration: AppDurations.micro,
                      curve: AppCurves.easeOut,
                      child: Text(
                        widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.labelLg.copyWith(color: fg),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Circular icon button with press bounce and optional count badge.
class AnimatedIconButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback? onTap;
  final double size;
  final int badgeCount;
  final bool showDot;
  final Widget? child;
  final int bounceTrigger;

  const AnimatedIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    this.onTap,
    this.size = 44,
    this.badgeCount = 0,
    this.showDot = false,
    this.child,
    this.bounceTrigger = 0,
  });

  @override
  State<AnimatedIconButton> createState() => _AnimatedIconButtonState();
}

class _AnimatedIconButtonState extends State<AnimatedIconButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
  }

  @override
  void didUpdateWidget(AnimatedIconButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.bounceTrigger != oldWidget.bounceTrigger &&
        !kTestEnvironment) {
      _bounce.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.label,
      child: Semantics(
        button: true,
        label: widget.label,
        child: Pressable(
          onTap: widget.onTap,
          pressedScale: 0.9,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: _bounce,
                  child: Container(
                    width: widget.size,
                    height: widget.size,
                    decoration: BoxDecoration(
                      color: widget.background,
                      shape: BoxShape.circle,
                    ),
                    clipBehavior: widget.child == null ? Clip.none : Clip.antiAlias,
                    alignment: Alignment.center,
                    child: widget.child ??
                        Icon(
                          widget.icon,
                          size: widget.size * 0.46,
                          color: widget.foreground,
                        ),
                  ),
                  builder: (context, child) {
                    if (_bounce.status != AnimationStatus.forward &&
                        _bounce.status != AnimationStatus.reverse) {
                      return child!;
                    }
                    final t = _bounce.value;
                    final pop = math.sin(t * math.pi);
                    return Transform.rotate(
                      angle: pop * 0.22,
                      child: Transform.scale(
                        scale: 1 + 0.14 * pop,
                        child: child,
                      ),
                    );
                  },
                ),
                if (widget.badgeCount > 0)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 18),
                      height: 18,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.coralHeart,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Text(
                        '${widget.badgeCount}',
                        style: AppTextStyles.labelXs.copyWith(
                          color: Colors.white,
                          fontSize: 9,
                          fontFeatures: kTabularFigures,
                        ),
                      ),
                    ),
                  )
                else if (widget.showDot)
                  Positioned(
                    top: 1,
                    right: 1,
                    child: Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: AppColors.coralHeart,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Gentle endless drift (float) for mascots, badges and HUD art.
/// Skipped entirely when reduced motion is requested.
class Floaty extends StatefulWidget {
  final Widget child;
  final double amplitude;
  final Duration period;
  final bool rotate;
  final bool enabled;

  const Floaty({
    super.key,
    required this.child,
    this.amplitude = 4,
    this.period = const Duration(milliseconds: 3200),
    this.rotate = false,
    this.enabled = true,
  });

  @override
  State<Floaty> createState() => _FloatyState();
}

class _FloatyState extends State<Floaty> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.period);
    if (widget.enabled && !kTestEnvironment) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(Floaty oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.period != oldWidget.period) _ctrl.duration = widget.period;
    if (widget.enabled && !kTestEnvironment && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    } else if ((!widget.enabled || kTestEnvironment) && _ctrl.isAnimating) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || !motionEnabled(context)) return widget.child;
    return AnimatedBuilder(
      animation: _ctrl,
      child: widget.child,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_ctrl.value) * 2 - 1;
        return Transform.translate(
          offset: Offset(0, t * widget.amplitude),
          child: widget.rotate
              ? Transform.rotate(angle: t * 0.04, child: child)
              : child,
        );
      },
    );
  }
}

/// Soft pulsing ring for attention dots and active badges.
class PulseDot extends StatefulWidget {
  final double size;
  final Color color;
  final bool enabled;

  const PulseDot({
    super.key,
    this.size = 10,
    required this.color,
    this.enabled = true,
  });

  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.enabled && !kTestEnvironment) _ctrl.repeat();
  }

  @override
  void didUpdateWidget(PulseDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !kTestEnvironment && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if ((!widget.enabled || kTestEnvironment) && _ctrl.isAnimating) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size * 2,
      height: widget.size * 2,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final t = reduceMotion(context) ? 0.0 : _ctrl.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              if (t > 0)
                Container(
                  width: widget.size + widget.size * t,
                  height: widget.size + widget.size * t,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color.withValues(alpha: 0.35 * (1 - t)),
                  ),
                ),
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Animates an integer toward a new value (number ticker / count-up).
class CountTicker extends StatelessWidget {
  final int value;
  final String Function(int) formatter;
  final TextStyle? style;
  final Duration duration;

  const CountTicker({
    super.key,
    required this.value,
    required this.formatter,
    this.style,
    this.duration = const Duration(milliseconds: 450),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: value.toDouble(), end: value.toDouble()),
      duration: reduceMotion(context) ? Duration.zero : duration,
      curve: AppCurves.easeOut,
      builder: (context, animated, _) {
        return Text(
          formatter(animated.round()),
          style: (style ?? AppTextStyles.headlineMd).copyWith(
            fontFeatures: kTabularFigures,
          ),
        );
      },
    );
  }
}

/// Quick side-to-side wiggle (rejected input / boss hit reaction).
/// Pass a new [trigger] value to play the wiggle.
class Wiggle extends StatefulWidget {
  final Widget child;
  final int trigger;
  final double amplitude;

  const Wiggle({
    super.key,
    required this.child,
    required this.trigger,
    this.amplitude = 6,
  });

  @override
  State<Wiggle> createState() => _WiggleState();
}

class _WiggleState extends State<Wiggle> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
  }

  @override
  void didUpdateWidget(Wiggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      child: widget.child,
      builder: (context, child) {
        if (_ctrl.isAnimating == false || reduceMotion(context)) {
          return child!;
        }
        final t = _ctrl.value;
        final dx = math.sin(t * math.pi * 6) * widget.amplitude * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
    );
  }
}

/// Floating combat number ("-45") that rises and fades out.
class FloatingDamage extends StatefulWidget {
  final int amount;
  final bool critical;
  final bool weakness;

  const FloatingDamage({
    super.key,
    required this.amount,
    this.critical = false,
    this.weakness = false,
  });

  @override
  State<FloatingDamage> createState() => _FloatingDamageState();
}

class _FloatingDamageState extends State<FloatingDamage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.critical ? 'CRIT -${widget.amount}' : '-${widget.amount}';
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = Curves.easeOut.transform(_ctrl.value);
        final opacity = _ctrl.value < 0.75
            ? 1.0
            : (1 - (_ctrl.value - 0.75) / 0.25).clamp(0.0, 1.0);
        final scale = _ctrl.value < 0.18
            ? 0.7 + (1.6 * (_ctrl.value / 0.18))
            : 1.0 - 0.25 * ((_ctrl.value - 0.18) / 0.82);
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, -44 * t),
            child: Transform.scale(
              scale: scale.clamp(0.7, 1.35),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: widget.critical
                      ? AppColors.coinGold
                      : (widget.weakness
                            ? AppColors.mint
                            : AppColors.coralHeart),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: AppColors.elevatedShadow,
                ),
                child: Text(
                  label,
                  style: AppTextStyles.labelLg.copyWith(
                    color: widget.critical
                        ? AppColors.onTertiaryContainer
                        : Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Pulsing glow for highlighted borders (roulette spin highlight).
class GlowBorder extends StatefulWidget {
  final Widget child;
  final bool active;
  final Color color;
  final double radius;

  const GlowBorder({
    super.key,
    required this.child,
    this.active = false,
    this.color = AppColors.primary,
    this.radius = AppRadius.md,
  });

  @override
  State<GlowBorder> createState() => _GlowBorderState();
}

class _GlowBorderState extends State<GlowBorder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (widget.active && !kTestEnvironment) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(GlowBorder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !kTestEnvironment && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    } else if ((!widget.active || kTestEnvironment) && _ctrl.isAnimating) {
      _ctrl.stop();
      _ctrl.value = 0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.35 * _ctrl.value),
                blurRadius: 18 * _ctrl.value,
                spreadRadius: 2 * _ctrl.value,
              ),
            ],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Legacy pulse helper kept for compatibility.
class PulseScale extends StatefulWidget {
  final Widget child;
  final bool active;
  final double minScale;
  final double maxScale;

  const PulseScale({
    super.key,
    required this.child,
    this.active = true,
    this.minScale = 0.97,
    this.maxScale = 1.03,
  });

  @override
  State<PulseScale> createState() => _PulseScaleState();
}

class _PulseScaleState extends State<PulseScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _scale = Tween<double>(
      begin: widget.minScale,
      end: widget.maxScale,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    if (widget.active && !kTestEnvironment) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(PulseScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !kTestEnvironment && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    } else if ((!widget.active || kTestEnvironment) && _ctrl.isAnimating) {
      _ctrl.stop();
      _ctrl.value = 0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active || !motionEnabled(context)) return widget.child;
    return ScaleTransition(scale: _scale, child: widget.child);
  }
}
