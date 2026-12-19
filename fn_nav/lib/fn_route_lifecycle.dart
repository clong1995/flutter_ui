import 'package:flutter/widgets.dart';
import 'package:fn_nav/fn_nav.dart';

class FnRouteLifecycle extends StatefulWidget {
  const new({
    required this.child,
    this.onDidPush,
    this.onDidPushNext,
    this.onDidPop,
    this.onDidPopNext,
    super.key,
  });

  final Widget child;

  //当前路由进入导航栈并订阅，如 页面初始化、首次进入
  final VoidCallback? onDidPush;
  //其他路由被压入当前路由上方，如	暂停视频、停止动画、失去焦点
  final VoidCallback? onDidPushNext;
  //当前路由被 Pop，	如路由退出前处理
  final VoidCallback? onDidPop;
  //上方路由被Pop， 当前路由重新显示，	如刷新数据、恢复状态
  final VoidCallback? onDidPopNext;

  @override
  State<FnRouteLifecycle> createState() => _FnRouteLifecycleState();
}

class _FnRouteLifecycleState extends State<FnRouteLifecycle> with RouteAware {
  Route<dynamic>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final route = FnNavScope.routeOf(context);

    if (identical(route, _route)) return;

    FnNav.routeObserver.unsubscribe(this);

    _route = route;

    if (route != null) {
      FnNav.routeObserver.subscribe(this, route);
    }
  }

  @override
  void didPush() {
    widget.onDidPush?.call();
  }

  @override
  void didPushNext() {
    widget.onDidPushNext?.call();
  }

  @override
  void didPop() {
    widget.onDidPop?.call();
  }

  @override
  void didPopNext() {
    widget.onDidPopNext?.call();
  }

  @override
  void dispose() {
    FnNav.routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
