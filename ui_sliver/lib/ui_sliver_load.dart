import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoActivityIndicator;
import 'package:flutter/widgets.dart';
import 'package:ui_sliver/ui_sliver_controller.dart';

/*
int _dataVersion = 0;

Future<int> _loadMore() async {
  final version = _dataVersion;

  final result = await api.fetchPage(page);

  if (!mounted || version != _dataVersion) return 0;

  setState(() {
    items.addAll(result.data);
    page++;
  });

  return result.data.length;
}*/

class UiSliverLoadMore extends StatefulWidget {
  const new({
    required this.controller,
    required this.onLoadMore,
    this.extent = 56,
    this.triggerExtent = 200,
    super.key,
  });

  final UiSliverController controller;
  final Future<int> Function() onLoadMore;

  final double extent;
  final double triggerExtent;

  @override
  State<UiSliverLoadMore> createState() => _UiSliverLoadMoreState();
}

class _UiSliverLoadMoreState extends State<UiSliverLoadMore> {
  bool _loading = false;
  bool _hasMore = true;
  bool _failed = false;
  bool _refreshing = false;
  bool _scheduled = false;

  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _syncControllerState();

    _attachController();
    _scheduleCheck();
  }

  @override
  void didUpdateWidget(covariant UiSliverLoadMore oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      _detachController();

      // 使旧 Controller 下的请求失效
      _requestId++;

      _loading = false;
      _failed = false;
      _hasMore = true;

      _syncControllerState();

      _attachController();
      _scheduleCheck();
    }
  }

  @override
  void dispose() {
    _detachController();
    super.dispose();
  }

  void _attachController() {
    widget.controller.addListener(_onScroll);
    widget.controller.refreshStatus.addListener(_onRefreshStatusChanged);
  }

  void _detachController() {
    widget.controller.removeListener(_onScroll);
    widget.controller.refreshStatus.removeListener(_onRefreshStatusChanged);
  }

  // 监听刷新状态
  void _onRefreshStatusChanged() {
    final status = widget.controller.refreshStatus.value;

    if (status == UiRefreshStatus.refreshing) {
      if (_refreshing) return;

      _refreshing = true;

      // 使正在执行的旧分页请求失效
      _requestId++;

      if (_loading) {
        setState(() => _loading = false);
      }

      return;
    }

    if (!_refreshing) return;

    _refreshing = false;

    if (status == UiRefreshStatus.completed) {
      final count = widget.controller.refreshCount ?? 0;
      setState(() {
        _hasMore = count > 0;
        _failed = false;
        _loading = false;
      });
    }

    if (status == UiRefreshStatus.failed) {
      setState(() {
        _loading = false;
      });
    }

    _scheduleCheck();
  }

  // 监听滚动
  void _onScroll() {
    if (_refreshing) return;

    final controller = widget.controller;

    if (!controller.hasClients) return;

    if (!controller.hasClients ||
        controller.positions.length != 1) {
      return;
    }

    final position = controller.positions.first;

    if (position.extentAfter <= widget.triggerExtent) {
      _scheduleCheck();
    }
  }

  // 延迟检查，避免布局过程中更新状态
  void _scheduleCheck() {
    if (_scheduled || _loading || _failed || !_hasMore || _refreshing) {
      return;
    }

    _scheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted || _loading || _failed || !_hasMore || _refreshing) return;

      final c = widget.controller;
      if (!c.hasClients || c.positions.length != 1) return;

      if (c.position.extentAfter <= widget.triggerExtent) {
        unawaited(_loadMore());
      }
    });
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore || _refreshing) return;

    final requestId = ++_requestId;

    setState(() {
      _loading = true;
      _failed = false;
    });

    try {
      final count = await widget.onLoadMore();

      if (!mounted || requestId != _requestId) return;

      setState(() {
        _hasMore = count > 0;
      });
    } on Object catch (e) {
      debugPrint('$e');
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _failed = true;
      });
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() => _loading = false);

        // 内容不足一屏时继续加载
        if (_hasMore && !_failed) {
          _scheduleCheck();
        }
      }
    }
  }

  Widget _buildFooter() {
    if (_loading) {
      return const CupertinoActivityIndicator();
    }

    if (_failed) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _loadMore,
        child: const Text('加载失败，点击重试'),
      );
    }

    if (!_hasMore) {
      return const Text('没有更多了');
    }

    return const SizedBox.shrink();
  }

  void _syncControllerState() {
    final controller = widget.controller;

    _refreshing = controller.isRefreshing;

    final count = controller.refreshCount;

    if (count != null) {
      _hasMore = count > 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: widget.extent,
        child: Center(child: _buildFooter()),
      ),
    );
  }
}
