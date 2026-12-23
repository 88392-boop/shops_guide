import 'package:flutter/material.dart';

import '../data/shops_data.dart';
import '../models/shop.dart';
import '../services/location_service.dart';
import '../services/feedback.dart';
import '../services/search_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';
import '../widgets/motion.dart';
import '../widgets/shop_thumb.dart';
import 'shop_details_screen.dart';

class _Turn {
  final String user;
  final String reply;
  final List<Shop> results;
  const _Turn({required this.user, required this.reply, required this.results});
}

/// مساعد أوفلاين: بيقرا الكلام ويرد من البيانات اللي جوّه التطبيق بس.
/// مش AI، ومفيش أي طلب شبكة. بيفهم أسماء الأماكن والأقسام وكلمات الوصف والمسافة،
/// وباقي الكلام بيرد عليه بصراحة إنه مش فاهمه.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<_Turn> _turns = <_Turn>[];
  bool _thinking = false;

  static const List<String> _examples = <String>[
    'أقرب صيدلية',
    'مطاعم في فيصل',
    'كافيه قريب',
    'دش ورسيفرات',
    'محتاج محل موبايلات',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _ask(String raw) async {
    final String q = raw.trim();
    if (q.isEmpty) {
      return;
    }
    UiFeedback.tap();
    setState(() => _thinking = true);
    final _Turn turn = _answer(q);
    // وقفة حقيقية عشان نقط التفكير تبان، بدل ما الرد يظهر في نفس الفريم.
    await Future<void>.delayed(
      Motion.reduced(context)
          ? const Duration(milliseconds: 150)
          : const Duration(milliseconds: 750),
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _turns.add(turn);
      _controller.clear();
      _thinking = false;
    });
  }

  _Turn _answer(String q) {
    final String norm = SearchService.clean(q);
    final bool wantsNear =
        RegExp(r'اقرب|قريب|جنبي|حولي|قريبه').hasMatch(norm);
    final String? cat = SearchService.categoryIn(q);

    List<Shop> results = SearchService.search(q);
    if (results.isEmpty && cat != null) {
      results = shops.where((Shop s) => s.category == cat).toList();
    }
    if (wantsNear) {
      final LatLng? origin = LocationService.device.value;
      if (origin != null) {
        results = List<Shop>.of(results)
          ..sort((Shop a, Shop b) {
            final double da = (a.lat != null && a.lng != null)
                ? LocationService.distanceKm(origin, LatLng(a.lat!, a.lng!))
                : double.infinity;
            final double db = (b.lat != null && b.lng != null)
                ? LocationService.distanceKm(origin, LatLng(b.lat!, b.lng!))
                : double.infinity;
            return da.compareTo(db);
          });
      }
    }

    final int total = results.length;
    final List<Shop> shown = results.take(6).toList();

    String reply;
    if (total == 0) {
      reply = 'مش لاقي حاجة بالكلام ده. جرّب كلمة قسم زي "صيدلية" أو "كافيه"، '
          'أو اسم محل، أو كلمة من الوصف زي "دش" أو "لابتوب".';
    } else if (total == 1) {
      reply = 'لقيت مكان واحد.';
    } else {
      reply = 'لقيت $total مكان${wantsNear && LocationService.device.value != null ? '، مرتبين بالأقرب' : ''}.'
          '${total > shown.length ? ' دول أول ${shown.length}.' : ''}';
    }

    return _Turn(user: q, reply: reply, results: shown);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: Stack(
        children: <Widget>[
          const AppBackdrop(),
          SafeArea(
            child: Column(
              children: <Widget>[
                _buildHeader(context),
                Expanded(
                  child: _turns.isEmpty && !_thinking
                      ? Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(
                                Space.screen, Space.xs, Space.screen, Space.m),
                            child: _buildEmpty(),
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(
                              Space.screen, Space.xs, Space.screen, Space.s),
                          children: <Widget>[
                            _buildIntro(),
                            ..._turns
                                .map((_Turn t) => Reveal(child: _buildTurn(t))),
                            if (_thinking) _buildThinking(),
                          ],
                        ),
                ),
                _buildInput(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
      child: Row(
        children: <Widget>[
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface,
                border: Border.all(color: AppColors.line),
              ),
              child: const Icon(Icons.arrow_forward_rounded,
                  size: 18, color: AppColors.text),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'مساعد الدليل',
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 19,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'شغال من غير إنترنت',
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 11,
                    letterSpacing: 0.4,
                    color: AppColors.textDim,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// شاشة فاضية: عنوان واحد كبير، سطر واحد، وأمثلة. مفيش كارت ولا زينة.
  Widget _buildEmpty() {
    return Padding(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('مساعد الدليل', style: AppType.micro),
          const SizedBox(height: Space.xs),
          const Text('اسأل عن أي محل', style: AppType.display),
          const SizedBox(height: Space.xs),
          const Text(
            'اسم محل، أو قسم زي صيدلية، أو كلمة من الوصف زي دش.',
            style: AppType.label,
          ),
          const SizedBox(height: Space.xl),
          Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            children: _examples.map((String e) {
              return GestureDetector(
                onTap: () => _ask(e),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Space.m,
                    vertical: Space.s,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Text(
                    e,
                    style: const TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 12.5,
                      color: AppColors.textDim,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: Space.xl),
          const Text(
            'شغال من غير إنترنت. المواعيد والأسعار مش في الدليل.',
            style: AppType.micro,
          ),
        ],
      ),
    );
  }

  Widget _buildIntro() {
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.s),
      child: const Text(
        'بيفهم اسم محل، أو قسم، أو كلمة من الوصف. المواعيد والأسعار مش في الدليل.',
        style: AppType.micro,
      ),
    );
  }

  Widget _buildTurn(_Turn turn) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.only(bottom: 8, top: 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(18),
                topLeft: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(4),
              ),
            ),
            child: Text(
              turn.user,
              style: const TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 13.5,
                color: AppColors.onAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(18),
                topLeft: Radius.circular(18),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(18),
              ),
              border: Border.all(color: AppColors.line),
            ),
            child: _Typewriter(turn.reply),
          ),
        ),
        ...turn.results.map((Shop s) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              radius: 18,
              padding: const EdgeInsets.all(9),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ShopDetailsScreen(shop: s),
                  ),
                );
              },
              child: Row(
                children: <Widget>[
                  ShopThumb(shop: s, size: 46, radius: 12),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          s.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${s.category} • ${s.address}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_left_rounded,
                      size: 16, color: AppColors.muted),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _buildThinking() {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: const _Dots(),
      ),
    );
  }

  Widget _buildInput() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.screen, Space.xs, Space.screen, Space.m),
      child: GlassCard(
        radius: Radii.card,
        padding: const EdgeInsets.symmetric(horizontal: Space.s, vertical: 2),
        child: Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                controller: _controller,
                style: const TextStyle(
                  fontFamily: 'Tajawal',
                  color: AppColors.text,
                  fontSize: 14,
                ),
                cursorColor: AppColors.accent,
                textInputAction: TextInputAction.send,
                onChanged: (_) => UiFeedback.key(),
                onSubmitted: _ask,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'أقرب صيدلية…',
                  hintStyle: AppType.label,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _ask(_controller.text),
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent,
                ),
                child: const Icon(Icons.send_rounded,
                    size: 18, color: AppColors.onAccent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


/// ظهور تدريجي للنص: بيبدأ فورًا وبسرعة قصيرة، مش تأخير.
class _Typewriter extends StatelessWidget {
  final String text;
  const _Typewriter(this.text);

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) {
      return Text(
        text,
        style: const TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 13.5,
          color: AppColors.text,
          height: 1.6,
        ),
      );
    }
    final int chars = text.length;
    final Duration d = Duration(milliseconds: (chars * 30).clamp(560, 1900));
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: d,
      curve: Curves.linear,
      builder: (BuildContext context, double t, Widget? _) {
        final int n = (chars * t).round().clamp(0, chars);
        final bool typing = n < chars;
        return Text(
          typing ? '${text.substring(0, n)}▍' : text,
          style: const TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 13.5,
            color: AppColors.text,
            height: 1.6,
          ),
        );
      },
    );
  }
}

/// نقط بتبض ببطء وقت ما الرد بيتجهز.
class _Dots extends StatefulWidget {
  const _Dots();

  @override
  State<_Dots> createState() => _DotsState();
}

class _DotsState extends State<_Dots> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (!Motion.reduced(context)) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (BuildContext context, Widget? _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List<Widget>.generate(3, (int i) {
            final double phase = (_c.value + i * 0.22) % 1.0;
            final double a =
                0.35 + 0.65 * (1 - (phase - 0.5).abs() * 2).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.neon.withValues(alpha: a),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
