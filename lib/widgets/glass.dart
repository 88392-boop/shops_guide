import 'dart:ui';

import 'package:flutter/material.dart';

import '../services/feedback.dart';
import '../theme/app_theme.dart';
import 'motion.dart';

/// كارت: سطح واحد، حد شعرة، وظل واحد. مفيش لمعة ولا توهّج،
/// لأن الكارت مش هو الحاجة المهمة في الشاشة.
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
    this.radius = Radii.card,
    this.padding = const EdgeInsets.all(Space.s),
    this.blur = 10,
    this.borderColor,
    this.gradient,
    this.onTap,
    this.glowColor = AppColors.accent,
    this.glow = 0,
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
            gradient: gradient ?? AppColors.cardGradient,
            borderRadius: br,
            border: Border.all(color: borderColor ?? AppColors.line),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
              if (glow > 0)
                BoxShadow(
                  color: glowColor.withValues(alpha: glow),
                  blurRadius: 30,
                  spreadRadius: -8,
                ),
            ],
          ),
          child: Padding(padding: padding, child: child),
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

/// هالة دائرية هادية، بتتستخدم بس لو محتاجين تركيز على حاجة واحدة.
class GlowOrb extends StatelessWidget {
  final double size;
  final Color color;
  final double opacity;

  const GlowOrb({
    super.key,
    required this.size,
    this.color = AppColors.accent,
    this.opacity = 0.10,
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
              color.withValues(alpha: opacity * 0.30),
              color.withValues(alpha: 0),
            ],
            stops: const <double>[0, 0.45, 1],
          ),
        ),
      ),
    );
  }
}

/// خلفية التطبيق: أرضية شبه سوداء، وضوء تركوازي واحد خفيف من فوق.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return const Stack(
      children: <Widget>[
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color(0xFF081214), AppColors.ground],
                stops: <double>[0, 0.55],
              ),
            ),
          ),
        ),
        Positioned(
          top: -220,
          right: -120,
          child: GlowOrb(size: 420, opacity: 0.14),
        ),
      ],
    );
  }
}

/// أيقونة نشاط داخل بلاطة هادية (بديل لما مفيش صورة).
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
        color: AppColors.surfaceHigh,
        border: Border.all(color: AppColors.line),
      ),
      child: Icon(icon, size: size * 0.46, color: AppColors.accentMuted),
    );
  }
}

/// عنوان قسم: ملصق صغير + خط شعرة. من غير أشرطة ولا توهّج.
class SectionLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const SectionLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(text, style: AppType.micro),
              const Spacer(),
              ?trailing,
            ],
          ),
          const SizedBox(height: Space.xs),
          const Divider(height: 1, thickness: 1, color: AppColors.line),
        ],
      ),
    );
  }
}

/// ظهور متدرّج لعناصر القائمة: مسافة 10 بكسل و260 مللي، مش أكتر.
class Appear extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration step;

  const Appear({
    super.key,
    required this.child,
    required this.index,
    this.step = const Duration(milliseconds: 35),
  });

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Motion.base,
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
      Future<void>.delayed(widget.step * widget.index.clamp(0, 8), () {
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
          begin: const Offset(0, 0.045),
          end: Offset.zero,
        ).animate(curve),
        child: widget.child,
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
      duration: Motion.reduced(context) ? Duration.zero : Motion.slow,
      curve: Interval(
        (delay.inMilliseconds / 620).clamp(0.0, 0.8),
        1,
        curve: Motion.curve,
      ),
      builder: (BuildContext context, double t, Widget? c) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(from.dx * (1 - t) * 24, from.dy * (1 - t) * 24),
            child: c,
          ),
        );
      },
      child: child,
    );
  }
}
