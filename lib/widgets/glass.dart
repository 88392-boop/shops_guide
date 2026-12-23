import 'dart:ui';

import 'package:flutter/material.dart';

import '../services/feedback.dart';
import '../theme/app_theme.dart';
import 'motion.dart';

/// كارت زجاجي: ضباب + حدود رقيقة + لمعة داخلية + ظل متراكم.
class GlassCard extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double blur;
  final Color? borderColor;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final Color glowColor;
  final double glow;

  const GlassCard({
    super.key,
    required this.child,
    this.radius = 24,
    this.padding = const EdgeInsets.all(14),
    this.blur = 18,
    this.borderColor,
    this.gradient,
    this.onTap,
    this.glowColor = AppColors.neon,
    this.glow = 0.05,
  });

  @override
  Widget build(BuildContext context) {
    final BorderRadius br = BorderRadius.circular(radius);
    final Widget content = ClipRRect(
      borderRadius: br,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            gradient: gradient ??
                const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: <Color>[Color(0x1FFFFFFF), Color(0x0BFFFFFF)],
                ),
            borderRadius: br,
            border: Border.all(
              color: borderColor ?? Colors.white.withValues(alpha: 0.15),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.42),
                blurRadius: 30,
                offset: const Offset(0, 16),
              ),
              BoxShadow(
                color: glowColor.withValues(alpha: glow),
                blurRadius: 40,
                spreadRadius: -6,
              ),
            ],
          ),
          child: Stack(
            children: <Widget>[
              // لمعة رفيعة على الحرف العلوي
              Positioned(
                top: 0,
                left: radius * 0.6,
                right: radius * 0.6,
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[
                        Colors.white.withValues(alpha: 0),
                        Colors.white.withValues(alpha: 0.26),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(padding: padding, child: child),
            ],
          ),
        ),
      ),
    );

    // أي كارت بيتداس عليه بيدّي كليك النظام + اهتزاز خفيف،
    // وبيتقفل مع كتم الصوت من الإعدادات.
    return GestureDetector(
      onTap: () {
        UiFeedback.tap();
        onTap?.call();
      },
      behavior: HitTestBehavior.opaque,
      child: content,
    );
  }
}

/// هالة نيون دائرية خلفية.
class GlowOrb extends StatelessWidget {
  final double size;
  final Color color;
  final double opacity;

  const GlowOrb({
    super.key,
    required this.size,
    this.color = AppColors.neon,
    this.opacity = 0.22,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[
              color.withValues(alpha: opacity),
              color.withValues(alpha: opacity * 0.35),
              color.withValues(alpha: 0),
            ],
            stops: const <double>[0, 0.45, 1],
          ),
        ),
      ),
    );
  }
}

/// خلفية التطبيق: تدرّج غامق + هالات.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.55, -0.85),
                radius: 1.5,
                colors: <Color>[
                  AppColors.tealGlow,
                  AppColors.deepTeal,
                  AppColors.ink,
                ],
                stops: <double>[0, 0.45, 1],
              ),
            ),
          ),
        ),
        const Positioned(
          top: -120,
          right: -80,
          child: GlowOrb(size: 340, opacity: 0.20),
        ),
        const Positioned(
          bottom: -140,
          left: -90,
          child: GlowOrb(size: 320, color: AppColors.cyan, opacity: 0.14),
        ),
      ],
    );
  }
}

/// أيقونة نشاط داخل بلاطة متدرّجة (بديل لطيف لما مفيش صورة).
class CategoryGlyph extends StatelessWidget {
  final IconData icon;
  final double size;

  const CategoryGlyph({super.key, required this.icon, this.size = 46});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            AppColors.neon.withValues(alpha: 0.28),
            AppColors.cyan.withValues(alpha: 0.12),
          ],
        ),
        border: Border.all(color: AppColors.neon.withValues(alpha: 0.35)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.neon.withValues(alpha: 0.18),
            blurRadius: 18,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Icon(icon, size: size * 0.5, color: AppColors.neon),
    );
  }
}

/// عنوان قسم بخط نيون صغير.
class SectionLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const SectionLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            gradient: AppColors.neonGradient,
            borderRadius: BorderRadius.circular(4),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.neon.withValues(alpha: 0.5),
                blurRadius: 10,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        const Spacer(),
        ?trailing,
      ],
    );
  }
}

/// ظهور متدرّج لعناصر القائمة.
class Appear extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration step;

  const Appear({
    super.key,
    required this.child,
    required this.index,
    this.step = const Duration(milliseconds: 55),
  });

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (Motion.reduced(context)) {
        _c.value = 1;
        return;
      }
      Future<void>.delayed(widget.step * widget.index.clamp(0, 10), () {
        if (mounted) _c.forward();
      });
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CurvedAnimation curve =
        CurvedAnimation(parent: _c, curve: Motion.curve);
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.16),
          end: Offset.zero,
        ).animate(curve),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.985, end: 1).animate(curve),
          child: widget.child,
        ),
      ),
    );
  }
}

/// حركة دخول بسيطة لكروت شاشة التفاصيل.
class Reveal extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final Offset from;

  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.from = const Offset(0, 0.12),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Motion.reduced(context)
          ? Duration.zero
          : const Duration(milliseconds: 460),
      curve: Interval(
        (delay.inMilliseconds / 620).clamp(0.0, 0.8),
        1,
        curve: Motion.curve,
      ),
      builder: (BuildContext context, double t, Widget? c) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(from.dx * (1 - t) * 40, from.dy * (1 - t) * 40),
            child: c,
          ),
        );
      },
      child: child,
    );
  }
}
