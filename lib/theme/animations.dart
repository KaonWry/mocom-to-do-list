import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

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

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _setPressed(true) : null,
      onTapUp: enabled ? (_) => _setPressed(false) : null,
      onTapCancel: enabled ? () => _setPressed(false) : null,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _pressed && enabled ? widget.pressedScale : 1.0,
        duration: AppDurations.press,
        curve: AppCurves.easeOut,
        child: widget.child,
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
