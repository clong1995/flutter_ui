import 'package:material_ui/material_ui.dart';
import 'package:ui_dashed_border/src/dashed_border_painter.dart';

class UiDashedBorder extends StatelessWidget {
  const new({
    required this.child,
    super.key,
    this.borderRadius,
    this.color,
    this.backgroundColor,
    this.padding = EdgeInsets.zero,
    this.strokeWidth,
    this.dashLength,
    this.gapLength,
  });

  final Widget child;
  final Color? color;
  final Color? backgroundColor;
  final double? strokeWidth;
  final double? dashLength; // 每段实线长度
  final double? gapLength; // 间隔长度
  final BorderRadius? borderRadius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: DashedBorderPainter(
        color: color,
        borderRadius: borderRadius,
        strokeWidth: strokeWidth,
        dashLength: dashLength,
        gapLength: gapLength,
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: borderRadius ?? .zero,
          color: backgroundColor,
        ),
        clipBehavior: .antiAlias,
        child: child,
      ),
    );
  }
}
