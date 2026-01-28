import 'dart:math' as math;
import 'package:calc/core/hvac/equipment/working_point_data.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// {@template working_point_chart.class}
/// График рабочей точки вентилятора.
/// 
/// Отображает:
/// - кривую вентилятора (ΔP = f(Q))
/// - рабочую точку системы
/// 
/// Чистый UI, без расчётов.
/// {@endtemplate}
class WorkingPointChart extends StatelessWidget {
  /// Данные для графика
  final WorkingPointData data;

  /// {@macro working_point_chart.class}
  const WorkingPointChart({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AspectRatio(
      aspectRatio: 1.4,
      child: CustomPaint(
        painter: _WorkingPointPainter(data, l10n),
      ),
    );
  }
}

/// Painter для графика рабочей точки
class _WorkingPointPainter extends CustomPainter {
  final WorkingPointData data;
  final AppLocalizations? l10n;

  _WorkingPointPainter(this.data, this.l10n);

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 40.0;
    final chartRect = Rect.fromLTWH(
      padding,
      padding,
      size.width - padding * 2,
      size.height - padding * 2,
    );

    _drawAxes(canvas, chartRect);
    _drawFanCurve(canvas, chartRect);
    if (data.systemCurve != null) {
      _drawSystemCurve(canvas, chartRect);
    }
    if (data.workingPoint != null) {
      _drawWorkingPoint(canvas, chartRect);
    }
    _drawLabels(canvas, chartRect, size);
  }

  void _drawAxes(Canvas canvas, Rect rect) {
    final axisPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 1;

    // Ось X (расход)
    canvas.drawLine(rect.bottomLeft, rect.bottomRight, axisPaint);
    // Ось Y (давление)
    canvas.drawLine(rect.bottomLeft, rect.topLeft, axisPaint);
  }

  void _drawFanCurve(Canvas canvas, Rect rect) {
    final paint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final curve = data.fan.pressureCurve.points;
    if (curve.isEmpty) return;

    final maxQ = curve.map((p) => p.q).reduce(math.max);
    final maxP = curve.map((p) => p.value).reduce(math.max);

    final path = Path();

    for (int i = 0; i < curve.length; i++) {
      final x = rect.left + (curve[i].q / maxQ) * rect.width;
      final y = rect.bottom - (curve[i].value / maxP) * rect.height;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  void _drawSystemCurve(Canvas canvas, Rect rect) {
    if (data.systemCurve == null) return;

    final paint = Paint()
      ..color = Colors.green
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final curve = data.fan.pressureCurve.points;
    if (curve.isEmpty) return;

    final maxQ = curve.map((p) => p.q).reduce(math.max);
    final maxP = curve.map((p) => p.value).reduce(math.max);

    final path = Path();
    const steps = 50;

    for (int i = 0; i <= steps; i++) {
      final q = (i / steps) * maxQ;
      final p = data.systemCurve!.pressureAt(q);

      final x = rect.left + (q / maxQ) * rect.width;
      final y = rect.bottom - (p / maxP) * rect.height;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  void _drawWorkingPoint(Canvas canvas, Rect rect) {
    if (data.workingPoint == null) return;

    final curve = data.fan.pressureCurve.points;
    if (curve.isEmpty) return;

    final maxQ = curve.map((p) => p.q).reduce(math.max);
    final maxP = curve.map((p) => p.value).reduce(math.max);

    final wp = data.workingPoint!;
    final x = rect.left + (wp.flow / maxQ) * rect.width;
    final y = rect.bottom - (wp.pressure / maxP) * rect.height;

    // Рисуем красную точку
    final pointPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(x, y), 6, pointPaint);

    // Рисуем крестик
    final crossPaint = Paint()
      ..color = Colors.red
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(x - 8, y),
      Offset(x + 8, y),
      crossPaint,
    );
    canvas.drawLine(
      Offset(x, y - 8),
      Offset(x, y + 8),
      crossPaint,
    );
  }

  void _drawLabels(Canvas canvas, Rect rect, Size size) {
    final textStyle = const TextStyle(
      fontSize: 12,
      color: Colors.black,
    );

    // Подпись оси X
    final xLabel = TextPainter(
      text: TextSpan(
        text: l10n?.airFlowUnitLabel ?? 'Расход воздуха, м³/с',
        style: textStyle,
      ),
      textDirection: TextDirection.ltr,
    );
    xLabel.layout();
    xLabel.paint(
      canvas,
      Offset(
        rect.left + rect.width / 2 - xLabel.width / 2,
        size.height - 20,
      ),
    );

    // Подпись оси Y
    final yLabel = TextPainter(
      text: TextSpan(
        text: l10n?.pressureUnitLabel ?? 'Давление, Па',
        style: textStyle,
      ),
      textDirection: TextDirection.ltr,
    );
    yLabel.layout();
    canvas.save();
    canvas.translate(15, rect.top + rect.height / 2);
    canvas.rotate(-math.pi / 2);
    yLabel.paint(canvas, Offset(-yLabel.width / 2, 0));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WorkingPointPainter oldDelegate) {
    return oldDelegate.data != data;
  }
}

