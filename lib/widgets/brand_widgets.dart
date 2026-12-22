import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models.dart';

class EngineerBrandBadge extends StatelessWidget {
  final double size;
  final bool showNameBelow;
  const EngineerBrandBadge({
    super.key,
    this.size = 44,
    this.showNameBelow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(2.5),
          child: ClipOval(
            child: Image.asset(
              'logo.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AppColors.darkSurface,
                alignment: Alignment.center,
                child: const Text(
                  'م.هيثم',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBright,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (showNameBelow) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.14),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primary.withOpacity(0.45)),
            ),
            child: const Text(
              'تصميم وتطوير م. هيثم طاهر حبيب',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 11.5,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class ScaleIconBadge extends StatelessWidget {
  final double size;
  const ScaleIconBadge({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF00C896), Color(0xFF00B0FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00C896).withOpacity(0.35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(Icons.scale_rounded, color: Colors.white, size: size * 0.56),
    );
  }
}

class AiCoachOrb extends StatelessWidget {
  final double size;
  const AiCoachOrb({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF8B5CF6), Color(0xFFEC4899), Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B5CF6).withOpacity(0.4),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(Icons.auto_awesome_rounded, color: Colors.white, size: size * 0.52),
    );
  }
}

class AnimatedRingProgress extends StatelessWidget {
  final double progress;
  final double size;
  final double strokeWidth;
  final Color color;
  final Color backgroundColor;
  final Widget child;

  const AnimatedRingProgress({
    super.key,
    required this.progress,
    required this.size,
    this.strokeWidth = 10,
    required this.color,
    required this.backgroundColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, val, _) {
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RingPainter(
              progress: val,
              strokeWidth: strokeWidth,
              color: color,
              backgroundColor: backgroundColor,
            ),
            child: Center(child: child),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color color;
  final Color backgroundColor;

  _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.color != color;
}

class WeightTrendChart extends StatelessWidget {
  final List<double> weights;
  final double targetWeight;
  final Color lineColor;
  final Color textColor;

  const WeightTrendChart({
    super.key,
    required this.weights,
    required this.targetWeight,
    required this.lineColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    if (weights.isEmpty) {
      return const Center(child: Text('لا توجد قياسات بعد'));
    }
    return CustomPaint(
      size: const Size(double.infinity, 180),
      painter: _WeightChartPainter(
        weights: weights,
        targetWeight: targetWeight,
        lineColor: lineColor,
        textColor: textColor,
      ),
    );
  }
}

class _WeightChartPainter extends CustomPainter {
  final List<double> weights;
  final double targetWeight;
  final Color lineColor;
  final Color textColor;

  _WeightChartPainter({
    required this.weights,
    required this.targetWeight,
    required this.lineColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final all = [...weights, if (targetWeight > 0) targetWeight];
    double minV = all.reduce(math.min) - 2;
    double maxV = all.reduce(math.max) + 2;
    if ((maxV - minV) < 4) {
      minV -= 2;
      maxV += 2;
    }

    const padL = 38.0, padR = 14.0, padT = 16.0, padB = 22.0;
    final chartW = size.width - padL - padR;
    final chartH = size.height - padT - padB;

    double yFor(double v) => padT + chartH * (1 - (v - minV) / (maxV - minV));

    // Grid lines
    final gridPaint = Paint()
      ..color = textColor.withOpacity(0.12)
      ..strokeWidth = 1;
    for (int i = 0; i <= 3; i++) {
      final y = padT + (chartH / 3) * i;
      canvas.drawLine(Offset(padL, y), Offset(size.width - padR, y), gridPaint);
      final val = maxV - ((maxV - minV) / 3) * i;
      final tp = TextPainter(
        text: TextSpan(
          text: val.toStringAsFixed(0),
          style: TextStyle(color: textColor.withOpacity(0.65), fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(4, y - tp.height / 2));
    }

    // Target dashed line
    if (targetWeight > 0) {
      final ty = yFor(targetWeight);
      final targetPaint = Paint()
        ..color = AppColors.accent
        ..strokeWidth = 1.6;
      for (double x = padL; x < size.width - padR; x += 10) {
        canvas.drawLine(
          Offset(x, ty),
          Offset(math.min(x + 6, size.width - padR), ty),
          targetPaint,
        );
      }
    }

    // Data line
    final path = Path();
    final points = <Offset>[];
    for (int i = 0; i < weights.length; i++) {
      final x = weights.length == 1
          ? padL + chartW / 2
          : padL + (chartW * i) / (weights.length - 1);
      final y = yFor(weights[i]);
      points.add(Offset(x, y));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, linePaint);

    final dotPaint = Paint()..color = lineColor;
    for (final pt in points) {
      canvas.drawCircle(pt, 4.5, dotPaint);
      canvas.drawCircle(pt, 2.0, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _WeightChartPainter old) => true;
}

class WeeklyComparisonChart extends StatelessWidget {
  final List<String> labels;
  final List<int> consumed;
  final List<int> burned;
  final Color textColor;

  const WeeklyComparisonChart({
    super.key,
    required this.labels,
    required this.consumed,
    required this.burned,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, 185),
      painter: _WeeklyBarPainter(
        labels: labels,
        consumed: consumed,
        burned: burned,
        textColor: textColor,
      ),
    );
  }
}

class _WeeklyBarPainter extends CustomPainter {
  final List<String> labels;
  final List<int> consumed;
  final List<int> burned;
  final Color textColor;

  _WeeklyBarPainter({
    required this.labels,
    required this.consumed,
    required this.burned,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final maxVal = math.max(
      500,
      math.max(
        consumed.isEmpty ? 0 : consumed.reduce(math.max),
        burned.isEmpty ? 0 : burned.reduce(math.max),
      ),
    );
    const padB = 26.0, padT = 12.0;
    final chartH = size.height - padB - padT;
    final n = labels.length;
    if (n == 0) return;
    final groupW = size.width / n;
    final barW = math.min(14.0, groupW * 0.28);

    for (int i = 0; i < n; i++) {
      final cx = groupW * i + groupW / 2;
      final cH = (consumed[i] / maxVal) * chartH;
      final bH = (burned[i] / maxVal) * chartH;

      final cRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - barW - 2, padT + chartH - cH, barW, math.max(2, cH)),
        const Radius.circular(5),
      );
      final bRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + 2, padT + chartH - bH, barW, math.max(2, bH)),
        const Radius.circular(5),
      );

      canvas.drawRRect(cRect, Paint()..color = AppColors.secondary);
      canvas.drawRRect(bRect, Paint()..color = AppColors.primary);

      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(color: textColor.withOpacity(0.8), fontSize: 10),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      tp.paint(canvas, Offset(cx - tp.width / 2, size.height - 18));
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyBarPainter old) => true;
}

Future<void> showShareAchievementDialog(
  BuildContext context, {
  required String userName,
  required int eatenCal,
  required int targetCal,
  required int burnedCal,
  required double currentWeight,
  required double targetWeight,
  required int streakDays,
}) async {
  await showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF00C896)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const EngineerBrandBadge(size: 56),
            const SizedBox(height: 10),
            const Text(
              'برنامج رياضي صحي',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'إنجاز $userName اليومي 🔥',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.28),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _shareStat('المستهلك', '$eatenCal', 'سعرة'),
                  _shareStat('المحروق', '$burnedCal', 'سعرة'),
                  _shareStat('السلسلة', '$streakDays', 'يوم'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'الوزن: ${currentWeight.toStringAsFixed(1)} كغ  ←  الهدف: ${targetWeight.toStringAsFixed(1)} كغ',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'تصميم وتطوير م. هيثم طاهر حبيب',
              style: TextStyle(color: Colors.white60, fontSize: 11),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                    ),
                    child: const Text('إغلاق'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final text = '🔥 إنجازي اليوم في تطبيق "برنامج رياضي صحي"\n'
                          '👤 $userName\n'
                          '🍽 السعرات المستهلكة: $eatenCal / $targetCal سعرة\n'
                          '🏃 السعرات المحروقة: $burnedCal سعرة\n'
                          '⚖️ الوزن: ${currentWeight.toStringAsFixed(1)} كغ (الهدف: ${targetWeight.toStringAsFixed(1)} كغ)\n'
                          '🔥 سلسلة الالتزام: $streakDays أيام متواصلة!\n'
                          'تصميم وتطوير م. هيثم طاهر حبيب';
                      Share.share(text);
                    },
                    icon: const Icon(Icons.share_rounded, size: 18),
                    label: const Text('مشاركة الستوري'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF0F2027),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _shareStat(String label, String value, String unit) {
  return Column(
    children: [
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      const SizedBox(height: 2),
      Text(
        value,
        style: const TextStyle(
          color: AppColors.primaryBright,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      Text(unit, style: const TextStyle(color: Colors.white60, fontSize: 10)),
    ],
  );
}
