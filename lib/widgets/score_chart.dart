import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../test_result.dart';

/// Grafik garis total skor dari waktu ke waktu. [results] urut dari terlama.
class ScoreChart extends StatelessWidget {
  const ScoreChart({super.key, required this.results, this.target});

  final List<TestResult> results;
  final int? target;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dates = MaterialLocalizations.of(context);
    return Semantics(
      container: true,
      label:
          'Grafik total skor. '
          '${results.map((r) => '${dates.formatShortDate(r.date)}: ${r.total}').join(', ')}.'
          '${target == null ? '' : ' Target $target.'}',
      child: SizedBox(
        height: 260,
        child: CustomPaint(
          painter: _ScorePainter(
            results: results,
            target: target,
            firstDate: dates.formatShortDate(results.first.date),
            lastDate: dates.formatShortDate(results.last.date),
            colors: theme.colorScheme,
            labelStyle: theme.textTheme.bodySmall!,
            // Label sumbu dibatasi supaya grafik tetap punya ruang
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.5),
          ),
        ),
      ),
    );
  }
}

class _ScorePainter extends CustomPainter {
  _ScorePainter({
    required this.results,
    required this.target,
    required this.firstDate,
    required this.lastDate,
    required this.colors,
    required this.labelStyle,
    required this.textScaler,
  });

  final List<TestResult> results;
  final int? target;
  final String firstDate;
  final String lastDate;
  final ColorScheme colors;
  final TextStyle labelStyle;
  final TextScaler textScaler;

  TextPainter _label(String text, {Color? color}) => TextPainter(
    text: TextSpan(
      text: text,
      style: labelStyle.copyWith(color: color ?? colors.onSurfaceVariant),
    ),
    textDirection: TextDirection.ltr,
    textScaler: textScaler,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final values = [for (final r in results) r.total, ?target];
    // Sumbu dibulatkan ke kelipatan 50, minimal satu langkah di atas dan bawah
    final low = (values.reduce(min) - 1) ~/ 50 * 50;
    final high = ((values.reduce(max) + 1) / 50).ceil() * 50;
    final lineHeight = _label('0').height;
    final area = Rect.fromLTRB(
      _label('$high').width + 12,
      lineHeight,
      size.width - 12,
      size.height - lineHeight - 12,
    );
    double y(num score) =>
        area.bottom - (score - low) / (high - low) * area.height;

    final grid = Paint()..color = colors.outlineVariant;
    for (var score = low; score <= high; score += 50) {
      canvas.drawLine(
        Offset(area.left, y(score)),
        Offset(area.right, y(score)),
        grid,
      );
      final label = _label('$score');
      label.paint(canvas, Offset(0, y(score) - label.height / 2));
    }

    final start = results.first.date;
    final span = results.last.date.difference(start).inHours;
    final points = [
      for (final r in results)
        Offset(
          span == 0
              ? area.center.dx
              : area.left +
                    8 +
                    r.date.difference(start).inHours / span * (area.width - 16),
          y(r.total),
        ),
    ];

    if (target case final target?) {
      final paint = Paint()
        ..color = colors.primary
        ..strokeWidth = 2;
      for (var x = area.left; x < area.right; x += 10) {
        canvas.drawLine(
          Offset(x, y(target)),
          Offset(min(x + 6, area.right), y(target)),
          paint,
        );
      }
      final label = _label('Target', color: colors.primary);
      label.paint(canvas, Offset(area.left + 4, y(target) - label.height - 2));
    }

    canvas.drawPath(
      Path()..addPolygon(points, false),
      Paint()
        ..color = colors.onSurface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
    for (final point in points) {
      canvas.drawCircle(point, 5, Paint()..color = colors.onSurface);
    }

    final dateTop = area.bottom + 12;
    if (span == 0) {
      final label = _label(firstDate);
      label.paint(canvas, Offset(area.center.dx - label.width / 2, dateTop));
    } else {
      _label(firstDate).paint(canvas, Offset(area.left, dateTop));
      final last = _label(lastDate);
      last.paint(canvas, Offset(area.right - last.width, dateTop));
    }
  }

  @override
  bool shouldRepaint(_ScorePainter old) =>
      old.results != results ||
      old.target != target ||
      old.colors != colors ||
      old.labelStyle != labelStyle ||
      old.textScaler != textScaler;
}
