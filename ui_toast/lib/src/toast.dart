import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:fn_nav/fn_nav.dart';
import 'package:ui_toast/src/message.dart';
import 'package:ui_toast/src/widget.dart';

class UiToast {
  new _();

  static GlobalKey<NavigatorState>? _navigatorKey;

  //
  // ignore:avoid_setters_without_getters
  static set navigatorKey(GlobalKey<NavigatorState> value) {
    _navigatorKey = value;
  }

  static Future<bool?>? show(UiToastMessage message, {bool root = false}) {
    final navContext = _navigatorKey?.currentContext;
    if (navContext == null) {
      return null;
    }

    return Navigator.of(
      navContext,
      rootNavigator: root,
    ).push<bool?>(_route(ToastWidget(message: message)));
  }

  static void Function()? showLoading({bool root = false}) {
    final navContext = _navigatorKey?.currentContext;
    if (navContext == null) {
      return null;
    }

    final route = _route<bool?>(const ToastLoadingWidget());

    Navigator.of(navContext, rootNavigator: root).push<bool?>(route);

    return () {
      if (route.isActive) {
        //避免重复关闭
        Navigator.of(navContext).removeRoute<bool?>(route, true);
      }
    };
  }

  static FnNavRoute<T?> _route<T>(Widget child) => FnNavRoute<T?>(
    opaque: false,
    barrierColor: const Color(0x00000000),
    builder: (context) => child,
  );
}
