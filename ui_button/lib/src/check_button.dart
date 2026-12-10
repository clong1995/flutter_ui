import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:rpx/ext.dart';
import 'package:ui_disable/ui_disable.dart';
import 'package:ui_theme/ui_theme.dart';

class UiCheckButton extends StatefulWidget {
  const new({
    required this.title,
    super.key,
    this.checked = false,
    this.onChanged,
  });

  final String title;
  final bool checked;

  final void Function(bool)? onChanged;

  @override
  State<UiCheckButton> createState() => _UiCheckButtonState();
}

class _UiCheckButtonState extends State<UiCheckButton> {
  bool checked = false;
  @override
  void initState() {
    super.initState();
    checked = widget.checked;
  }

  @override
  Widget build(BuildContext context) {
    final color = UiTheme.primaryColor;
    final Widget child = Container(
      constraints: BoxConstraints(minHeight: 24.r),
      decoration: BoxDecoration(
        color: checked ? color.withAlpha(25) : const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(5.r),
        border: Border.all(color: checked ? color : const Color(0xFF9E9E9E)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 5.r),
          if (checked)
            Icon(Icons.check_box_rounded, color: color)
          else
            const Icon(
              Icons.check_box_outline_blank_rounded,
              color: Color(0xFF9E9E9E),
            ),
          SizedBox(width: 5.r),
          Text(widget.title, style: TextStyle(color: checked ? color : null)),
          SizedBox(width: 5.r),
        ],
      ),
    );
    return widget.onChanged == null
        ? UiDisable(child: child)
        : MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                checked = !checked;
                setState(() {});
                widget.onChanged!(checked);
              },
              child: child,
            ),
          );
  }
}
