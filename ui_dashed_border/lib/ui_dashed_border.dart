import 'package:material_ui/material_ui.dart';
import 'package:ui_dashed_border/src/dashed_border_painter.dart';

class UiDashedBorder extends StatelessWidget {
  const new({
    required this.child,
    super.key,
    this.radius,
    this.color,
    this.padding = EdgeInsets.zero,
    this.strokeWidth,
    this.dashLength,
    this.gapLength,
  });

  final Widget child;
  final Color? color;
  final double? strokeWidth;
  final double? dashLength; // 每段实线长度
  final double? gapLength; // 间隔长度
  final double? radius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: DashedBorderPainter(
        color: color,
        radius: radius,
        strokeWidth: strokeWidth,
        dashLength: dashLength,
        gapLength: gapLength,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
