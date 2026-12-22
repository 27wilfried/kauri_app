import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/expense.dart';
import '../theme/kauri_theme.dart';

class InteractiveBarChart extends StatelessWidget {
  const InteractiveBarChart({
    super.key,
    required this.points,
    required this.selectedIndex,
    required this.onSelect,
    this.dailyTargetXof,
  });

  final List<BarPoint> points;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final int? dailyTargetXof;

  @override
  Widget build(BuildContext context) {
    final k = context.kauri;
    final maxData = points.fold<int>(
      0,
      (m, p) => p.amountXof > m ? p.amountXof : m,
    );
    final maxVal = math.max(
      maxData,
      math.max(dailyTargetXof ?? 0, 1000),
    );
    const maxBarHeight = 128.0;

    return SizedBox(
      height: 162,
      child: Stack(
        children: [
          if (dailyTargetXof != null && dailyTargetXof! > 0)
            Positioned(
              left: 0,
              right: 0,
              bottom: 28 + (dailyTargetXof! / maxVal).clamp(0.0, 1.0) * maxBarHeight,
              child: CustomPaint(
                size: const Size(double.infinity, 1),
                painter: _DashedLinePainter(
                  color: k.muted.withValues(alpha: 0.35),
                ),
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(points.length, (i) {
              final pt = points[i];
              final isSelected = i == selectedIndex;
              final h = pt.amountXof == 0
                  ? 8.0
                  : math.max(10.0, (pt.amountXof / maxVal) * maxBarHeight);
              final isOver =
                  dailyTargetXof != null && pt.amountXof > dailyTargetXof!;
              final barColor = isSelected
                  ? (isOver ? k.danger : k.accent)
                  : k.barTrack;

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        width: 28,
                        height: h,
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(9),
                            bottom: Radius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        pt.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? k.text : k.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2;
    const dashWidth = 5.0;
    const dashSpace = 4.0;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dashWidth, 0), paint);
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}

class DonutSegment {
  const DonutSegment({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;
}

class CategoryDonutChart extends StatelessWidget {
  const CategoryDonutChart({
    super.key,
    required this.segments,
    this.size = 104,
    this.strokeWidth = 14,
  });

  final List<DonutSegment> segments;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final k = context.kauri;
    final total = segments.fold<int>(0, (s, seg) => s + seg.value);
    final top = segments.isNotEmpty ? segments.first : null;
    final topPct = (total > 0 && top != null)
        ? ((top.value / total) * 100).round()
        : 0;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _DonutPainter(
              segments: segments,
              total: total,
              strokeWidth: strokeWidth,
              emptyColor: k.barTrack,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                total > 0 ? '$topPct%' : '0%',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: k.text,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                top != null && total > 0
                    ? (top.label.length > 7
                        ? '${top.label.substring(0, 6)}.'
                        : top.label)
                    : 'Vide',
                style: TextStyle(fontSize: 11, color: k.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.segments,
    required this.total,
    required this.strokeWidth,
    required this.emptyColor,
  });

  final List<DonutSegment> segments;
  final int total;
  final double strokeWidth;
  final Color emptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = emptyColor;
    canvas.drawCircle(center, radius, bgPaint);

    if (total <= 0) return;

    double startAngle = -math.pi / 2;
    for (final seg in segments) {
      if (seg.value <= 0) continue;
      final sweep = (seg.value / total) * (2 * math.pi);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt
        ..color = seg.color;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.total != total ||
      oldDelegate.segments != segments ||
      oldDelegate.emptyColor != emptyColor;
}
