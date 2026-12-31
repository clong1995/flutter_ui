import 'package:flutter/cupertino.dart';
import 'package:http/http.dart';

/// 检测资源地址是否可访问
///
/// [url] 完整的 资源地址，可包含特殊字符。
/// [timeout] 超时时间，默认 5 秒。
///
/// 返回 true 表示资源可访问（状态码 200~299），否则返回 false。
Future<bool> uiUploadAccessible(
  String url, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  try {
    // 关键：对 URL 进行编码，处理特殊字符
    final encodedUrl = Uri.encodeFull(url);
    final uri = Uri.parse(encodedUrl);

    // 使用 http 包发送 HEAD 请求
    final response = await head(uri).timeout(timeout);

    // 2xx 表示资源存在且可正常访问
    // 404 表示 Object 不存在，403 表示权限不足等，均视为不可访问
    return response.statusCode >= 200 && response.statusCode < 300;
  } on Exception catch (e, st) {
    debugPrint('检测失败: $e\n$st');
    return false;
  }
}
