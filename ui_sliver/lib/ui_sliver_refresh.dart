import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoSliverRefreshControl, CupertinoTheme, CupertinoThemeData;
import 'package:flutter/widgets.dart';
import 'package:ui_sliver/ui_sliver_controller.dart';
import 'package:ui_toast/ui_toast.dart';


/*
int _dataVersion = 0;

Future<int> _refresh() async {
  final version = ++_dataVersion;

  final result = await api.fetchPage(1);

  if (!mounted || version != _dataVersion) return 0;

  setState(() {
    items
      ..clear()
      ..addAll(result.data);

    page = 2;
  });

  return result.data.length;
}*/

class UiSliverRefresh extends StatefulWidget {
  const new({required this.controller, required this.onRefresh, super.key});

  final UiSliverController controller;
  final Future<int> Function() onRefresh;

  @override
  State<UiSliverRefresh> createState() => _UiSliverRefreshState();
}

class _UiSliverRefreshState extends State<UiSliverRefresh> {
  @override
  Widget build(BuildContext context) {
    return CupertinoTheme(
      data: const CupertinoThemeData(brightness: Brightness.light),
      child: CupertinoSliverRefreshControl(
        onRefresh: () async {
          final controller = widget.controller..beginRefresh();
          try {
            final count = await widget.onRefresh();
            controller.completeRefresh(count);
            unawaited(UiToast.show(UiToastMessage.success()..text = '刷新完成'));
          } on Object catch (e) {
            debugPrint('$e');
            controller.failRefresh();
            rethrow;
          }
        },
      ),
    );
  }
}
