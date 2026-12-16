import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

enum UiRefreshStatus { idle, refreshing, completed, failed }

class UiSliverController extends ScrollController {
  final ValueNotifier<UiRefreshStatus> _refreshStatus = ValueNotifier(
    UiRefreshStatus.idle,
  );

  int? _refreshCount;

  ValueListenable<UiRefreshStatus> get refreshStatus => _refreshStatus;

  int? get refreshCount => _refreshCount;

  bool get isRefreshing => _refreshStatus.value == UiRefreshStatus.refreshing;

  void beginRefresh() {
    _refreshStatus.value = UiRefreshStatus.refreshing;
  }

  void completeRefresh(int count) {
    _refreshCount = count;
    _refreshStatus.value = UiRefreshStatus.completed;
  }

  void failRefresh() {
    _refreshStatus.value = UiRefreshStatus.failed;
  }

  @override
  void dispose() {
    _refreshStatus.dispose();
    super.dispose();
  }
}
