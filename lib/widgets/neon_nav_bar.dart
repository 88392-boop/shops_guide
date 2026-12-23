import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../services/feedback.dart';
import '../theme/app_theme.dart';

class NavItem {
  final IconData icon;
  final String label;
  const NavItem(this.icon, this.label);
}

/// ناف بار زجاجي: عدسة نيون سايلة بتتحرك بين العناصر + زرار عائم في النص.
class NeonNavBar extends StatefulWidget {
  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onCenterTap;
  final List<NavItem> items;

  const NeonNavBar({
    super.key,
    required this.index,
    required this.onSelect,
    required this.onCenterTap,
    required this.items,
  });

  @override
  State<NeonNavBar> createState() => _NeonNavBarState();
}

class _NeonNavBarState extends State<NeonNavBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: 1,
  );
  late int _from = widget.index;

  @override
  void didUpdateWidget(covariant NeonNavBar old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      _from = old.index;
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;

    return SizedBox(
      height: 106,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            left: 14,
            right: 14,
            bottom: 16,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Container(
                  height: 76,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[Color(0xE60B2226), Color(0xF2051114)],
                    ),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.11),
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.55),
                        blurRadius: 28,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: <Widget>[
                      // خط لمعة رفيع على الحرف العلوي
                      Positioned(
                        top: 0,
                        left: 18,
                        right: 18,
                        child: Container(
                          height: 1,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: <Color>[
                                Colors.white.withValues(alpha: 0),
                                Colors.white.withValues(alpha: 0.22),
                                Colors.white.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      LayoutBuilder(
                        builder: (BuildContext context, BoxConstraints c) {
                          final double itemWidth = c.maxWidth / widget.items.length;
                          double centerOf(int i) {
                            final int visual = rtl ? widget.items.length - 1 - i : i;
                            return visual * itemWidth + itemWidth / 2;
                          }

                          return AnimatedBuilder(
                            animation: _c,
                            builder: (BuildContext context, Widget? _) {
                              final double t = Curves.easeInOutCubic
                                  .transform(_c.value.clamp(0.0, 1.0));
                              final double fromX = centerOf(_from);
                              final double toX = centerOf(widget.index);
                              final double x = fromX + (toX - fromX) * t;
                              // العدسة بتتمط شوية في وسط الحركة (إحساس سايل)
                              final double bulge =
                                  math.sin(math.pi * _c.value) * 12;
                              final double w =
                                  (itemWidth - 16 + bulge).clamp(56.0, itemWidth + 8);
                              final double bloom = 0.22 + 0.30 * math.sin(math.pi * _c.value);

                              return Stack(
                                children: <Widget>[
                                  Positioned(
                                    left: x - w / 2,
                                    top: 9,
                                    child: _Lens(width: w, bloom: bloom),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      ),
                      Row(
                        children: List<Widget>.generate(
                          widget.items.length,
                          (int i) {
                            final bool selected = i == widget.index;
                            return Expanded(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(24),
                                splashColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () {
                                  UiFeedback.tap();
                                  widget.onSelect(i);
                                },
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    TweenAnimationBuilder<double>(
                                      tween: Tween<double>(
                                        begin: 0,
                                        end: selected ? 1 : 0,
                                      ),
                                      duration: const Duration(milliseconds: 380),
                                      curve: Curves.easeOut,
                                      builder: (BuildContext context, double v,
                                          Widget? child) {
                                        return Transform.translate(
                                          offset: Offset(0, -2 * v),
                                          child: Icon(
                                            widget.items[i].icon,
                                            size: 20 + 2 * v,
                                            color: Color.lerp(
                                              AppColors.muted,
                                              AppColors.neon,
                                              v,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 4),
                                    TweenAnimationBuilder<double>(
                                      tween: Tween<double>(
                                        begin: 0,
                                        end: selected ? 1 : 0,
                                      ),
                                      duration: const Duration(milliseconds: 380),
                                      builder: (BuildContext context, double v,
                                          Widget? child) {
                                        return Text(
                                          widget.items[i].label,
                                          style: TextStyle(
                                            fontFamily: 'Tajawal',
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: Color.lerp(
                                              AppColors.muted,
                                              AppColors.text,
                                              v,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(child: _CenterButton(onTap: widget.onCenterTap)),
          ),
        ],
      ),
    );
  }
}

/// عدسة النيون: تدرّج ناعم + بوردر + هالة جوه الحدود.
class _Lens extends StatelessWidget {
  final double width;
  final double bloom;

  const _Lens({required this.width, required this.bloom});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 58,
      child: Stack(
        children: <Widget>[
          // الهالة (جوه الحدود، مش بره)
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: RadialGradient(
                  radius: 0.9,
                  colors: <Color>[
                    AppColors.neon.withValues(alpha: bloom * 0.55),
                    AppColors.neon.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    AppColors.neon.withValues(alpha: 0.26),
                    AppColors.neon.withValues(alpha: 0.05),
                  ],
                ),
                border: Border.all(
                  color: AppColors.neon.withValues(alpha: 0.55),
                  width: 1.1,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.neon.withValues(alpha: 0.18),
                    blurRadius: 16,
                    spreadRadius: -6,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CenterButton extends StatefulWidget {
  final VoidCallback onTap;
  const _CenterButton({required this.onTap});

  @override
  State<_CenterButton> createState() => _CenterButtonState();
}

class _CenterButtonState extends State<_CenterButton> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.93),
      onTapUp: (_) => setState(() => _scale = 1),
      onTapCancel: () => setState(() => _scale = 1),
      onTap: () {
        UiFeedback.tap();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: <Color>[AppColors.neon, AppColors.cyan],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.neon.withValues(alpha: 0.45),
                blurRadius: 26,
                spreadRadius: 1,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(Icons.search_rounded,
              color: Color(0xFF04211F), size: 28),
        ),
      ),
    );
  }
}
