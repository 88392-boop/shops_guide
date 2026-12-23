import 'package:audioplayers/audioplayers.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/audio_manifest.dart';
import '../services/sound_settings.dart';
import '../services/feedback.dart';
import '../theme/app_theme.dart';
import 'motion.dart';
import 'glass.dart';

/// كارت التعليق الصوتي: بيشغّل ملف من assets بس، أوفلاين تمامًا.
/// بيشتغل تلقائي أول ما المكان يتفتح، وفيه إيقاف وإعادة.
/// لو المكان لسه ملوش ملف، بيقول كده بصراحة بدل ما يدّعي إن فيه صوت.
class SoundCard extends StatefulWidget {
  final String shopId;

  const SoundCard({super.key, required this.shopId});

  @override
  State<SoundCard> createState() => _SoundCardState();
}

class _SoundCardState extends State<SoundCard> {
  final AudioPlayer _player = AudioPlayer();
  bool _playing = false;
  bool _finished = false;
  Duration _position = Duration.zero;
  Duration _total = Duration.zero;
  String? _error;
  bool _autoplayed = false;

  @override
  void initState() {
    super.initState();
    _player.onPositionChanged.listen((Duration p) {
      if (mounted) setState(() => _position = p);
    });
    _player.onDurationChanged.listen((Duration d) {
      if (mounted) setState(() => _total = d);
    });
    _player.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _playing = false;
          _finished = true;
          _position = _total;
        });
      }
    });
    SoundSettings.muted.addListener(_onMuteChanged);
    // تشغيل تلقائي أول ما المكان يتفتح، إلا لو الصوت مكتوم
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_autoplayed && mounted) {
        _autoplayed = true;
        final String? asset = audioFileFor(widget.shopId);
        if (asset != null && !SoundSettings.muted.value) {
          _play(asset);
        }
      }
    });
  }

  void _onMuteChanged() {
    if (SoundSettings.muted.value && _playing) {
      _stop();
    }
  }

  @override
  void dispose() {
    SoundSettings.muted.removeListener(_onMuteChanged);
    _player.stop();
    _player.dispose();
    super.dispose();
  }

  Future<void> _play(String asset) async {
    try {
      await _player.stop();
      await _player.play(AssetSource(asset.replaceFirst('assets/', '')));
      if (mounted) {
        setState(() {
          _playing = true;
          _finished = false;
          _error = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _playing = false;
          _error = 'مش قادر أشغّل الصوت على الجهاز ده';
        });
      }
    }
  }

  Future<void> _stop() async {
    await _player.stop();
    if (mounted) {
      setState(() {
        _playing = false;
        _position = Duration.zero;
      });
    }
  }

  String _fmt(Duration d) {
    final int m = d.inMinutes;
    final int s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final String? asset = audioFileFor(widget.shopId);
    final double progress = _total.inMilliseconds == 0
        ? 0
        : (_position.inMilliseconds / _total.inMilliseconds).clamp(0.0, 1.0);

    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.all(14),
      glowColor: AppColors.cyan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              GestureDetector(
                onTap: asset == null
                    ? null
                    : () {
                        UiFeedback.tap();
                        if (_playing) {
                          _player.pause();
                          setState(() => _playing = false);
                        } else {
                          _play(asset);
                        }
                      },
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: asset == null
                        ? const LinearGradient(
                            colors: <Color>[Color(0xFF1B2A2C), Color(0xFF14201F)],
                          )
                        : AppColors.neonGradient,
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.18)),
                    boxShadow: asset == null
                        ? null
                        : <BoxShadow>[
                            BoxShadow(
                              color: AppColors.neon.withValues(alpha: 0.35),
                              blurRadius: 18,
                            ),
                          ],
                  ),
                  child: Icon(
                    asset == null
                        ? Icons.volume_off_rounded
                        : (_playing
                            ? Icons.pause_rounded
                            : (_finished
                                ? Icons.replay_rounded
                                : Icons.play_arrow_rounded)),
                    color:
                        asset == null ? AppColors.muted : const Color(0xFF04211F),
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Text(
                          'اسمع عن المكان',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.cyan.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'أوفلاين',
                            style: TextStyle(fontSize: 9, color: AppColors.cyan),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      asset == null
                          ? 'التعليق الصوتي للمكان ده لسه مش متولّد'
                          : (_error ?? audioDisclaimer),
                      style:
                          const TextStyle(fontSize: 10.5, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              if (asset != null && _playing)
                GestureDetector(
                  onTap: () {
                    UiFeedback.tap();
                    _stop();
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.stop_rounded,
                        size: 20, color: AppColors.muted),
                  ),
                ),
            ],
          ),
          if (asset != null) ...<Widget>[
            const SizedBox(height: 10),
            SizedBox(
              height: 26,
              width: double.infinity,
              child: CustomPaint(
                painter: _WavePainter(
                  progress: progress,
                  playing: _playing,
                  seed: widget.shopId.hashCode % 7,
                  animate: !Motion.reduced(context),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                Text(
                  _fmt(_position),
                  style: const TextStyle(fontSize: 10, color: AppColors.muted),
                ),
                const Spacer(),
                Text(
                  _total > Duration.zero ? _fmt(_total) : '--:--',
                  style: const TextStyle(fontSize: 10, color: AppColors.muted),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}


/// شكل موجي بسيط: بيتحرك مع البلاي، وثابت لما يكون واقف.
class _WavePainter extends CustomPainter {
  final double progress;
  final bool playing;
  final int seed;
  final bool animate;

  _WavePainter({
    required this.progress,
    required this.playing,
    required this.seed,
    required this.animate,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const int bars = 34;
    final double gap = 2.5;
    final double w = (size.width - gap * (bars - 1)) / bars;
    final Paint paint = Paint()..strokeCap = StrokeCap.round;

    for (int i = 0; i < bars; i++) {
      final double t = i / (bars - 1);
      final double base = 0.35 +
          0.32 * math.sin((i + seed) * 0.9) +
          0.18 * math.sin((i + seed) * 2.3 + 1.1);
      final double live = playing && animate
          ? 0.18 * math.sin((i * 0.8) + progress * math.pi * 12)
          : 0.0;
      final double h = ((base + live).clamp(0.12, 1.0)) * size.height;
      final bool done = t <= progress;
      paint.color = done
          ? AppColors.neon
          : AppColors.muted.withValues(alpha: 0.28);
      final double x = i * (w + gap) + w / 2;
      canvas.drawLine(
        Offset(x, (size.height - h) / 2),
        Offset(x, (size.height + h) / 2),
        paint..strokeWidth = w,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) =>
      old.progress != progress || old.playing != playing;
}
