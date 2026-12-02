import 'package:material_ui/material_ui.dart';
import 'package:rpx/ext.dart';

class DashedBorderPainter extends CustomPainter {
  final Color? color;
  final double? strokeWidth;
  final double? dashLength; // 每段实线长度
  final double? gapLength; // 间隔长度
  final double? radius;

  DashedBorderPainter({
    this.color,
    this.strokeWidth,
    this.dashLength,
    this.gapLength,
    this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sw = strokeWidth ?? 1.r;
    final r = radius ?? 0;
    final c = color ?? Colors.grey;

    final paint = Paint()
      ..color = c
      ..strokeWidth = sw
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // 内缩半个线宽，避免边框被裁切
    final inset = sw / 2;
    final rect = Rect.fromLTWH(inset, inset, size.width - sw, size.height - sw);

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(r)));

    canvas.drawPath(_buildDashPath(path), paint);
  }

  Path _buildDashPath(Path source) {
    final dl = dashLength ?? 1.r;
    final gl = gapLength ?? 1.r;
    final result = Path();
    for (final metric in source.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final end = (distance + dl).clamp(0.0, metric.length);
        result.addPath(metric.extractPath(distance, end), Offset.zero);
        distance += dl + gl;
      }
    }
    return result;
  }

  @override
  bool shouldRepaint(covariant DashedBorderPainter old) =>
      color != old.color ||
      strokeWidth != old.strokeWidth ||
      dashLength != old.dashLength ||
      gapLength != old.gapLength ||
      radius != old.radius;
}
