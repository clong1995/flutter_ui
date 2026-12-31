import 'package:flutter/widgets.dart';

class UiWebview extends StatefulWidget {
  const new({this.register, this.url = '', this.html = '', this.script = '', super.key});

  final String url;
  final String html;
  final String script;
  final Map<String, Future<dynamic> Function(dynamic json)>? register;

  @override
  State<UiWebview> createState() => _MyPlatformWidgetState();
}

class _MyPlatformWidgetState extends State<UiWebview> {
  @override
  Widget build(BuildContext context) {
    throw UnsupportedError('未知平台，无法创建 Widget');
  }
}
