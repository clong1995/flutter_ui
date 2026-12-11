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
  void didUpdateWidget(covariant UiCheckButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.checked != widget.checked) {
      checked = widget.checked;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = UiTheme.primaryColor;
    return UiDisable(
      disable: widget.onChanged == null,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            checked = !checked;
            setState(() {});
            widget.onChanged!(checked);
          },
          child: Container(
            constraints: BoxConstraints(minHeight: 24.r),
            decoration: BoxDecoration(
              color: checked ? color.withAlpha(25) : const Color(0xFFFFFFFF),
              borderRadius: BorderRadius.circular(5.r),
              border: Border.all(
                color: checked ? color : const Color(0xFF9E9E9E),
              ),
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
                Text(
                  widget.title,
                  style: TextStyle(color: checked ? color : null),
                ),
                SizedBox(width: 5.r),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class UiCheckButtonGroup<T> extends StatefulWidget {
  const new({
    required this.item,
    this.value,
    super.key,
    this.onChanged,
    this.spacing = 0,
    this.runSpacing = 0,
  });

  final T? value;
  final Map<String, T> item;
  final double spacing;
  final double runSpacing;

  final void Function(T?)? onChanged;

  @override
  State<UiCheckButtonGroup<T>> createState() => _UiCheckButtonGroupState<T>();
}

class _UiCheckButtonGroupState<T> extends State<UiCheckButtonGroup<T>> {
  T? value;

  @override
  void didUpdateWidget(covariant UiCheckButtonGroup<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      value = widget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: widget.spacing,
      runSpacing: widget.runSpacing,
      children: widget.item.entries.map((e) {
        return UiCheckButton(
          title: e.key,
          checked: value == e.value,
          onChanged: widget.onChanged == null
              ? null
              : (val) {
                  value = val ? e.value : null;
                  setState(() {});
                  widget.onChanged!(value);
                },
        );
      }).toList(),
    );
  }
}
