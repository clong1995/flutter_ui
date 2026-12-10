import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:fn_security/fn_security.dart';
import 'package:http/http.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:thermion_flutter/thermion_flutter.dart';

class UiModelViewer extends StatefulWidget {
  const new({required this.url, super.key});

  final String url;

  @override
  State<UiModelViewer> createState() => _UiModelViewerState();
}

class _UiModelViewerState extends State<UiModelViewer> {
  String modelUri = '';
  String? error;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(prepareModel());
  }

  // 检查缓存，没有则下载
  Future<void> prepareModel() async {
    setState(() {
      loading = true;
      modelUri = '';
      error = null;
    });

    try {
      final uri = Uri.parse(widget.url);

      // 从 URL 提取文件名
      final fileName = p.basename(uri.path);

      if (fileName.isEmpty || fileName == '.') {
        throw Exception('无法获取模型文件名');
      }

      final modelName = FnSecurity.md5(fileName);



      // 获取应用数据目录
      final directory = await getApplicationSupportDirectory();

      final cacheDir = Directory(p.join(directory.path, 'model'));

      if (!cacheDir.existsSync()) {
        await cacheDir.create(recursive: true);
      }

      final file = File(p.join(cacheDir.path, modelName));

      // 检查缓存
      if (!file.existsSync() || await file.length() == 0) {
        await _downloadModel(file);
      }

      if (!mounted) return;

      setState(() {
        modelUri = modelFileUri(file);
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  // 下载模型到本地
  Future<void> _downloadModel(File file) async {
    final tempFile = File('${file.path}.download');

    try {
      final response = await get(Uri.parse(widget.url))
          .timeout(const Duration(seconds: 60));

      if (response.statusCode != 200) {
        throw Exception('模型下载失败: ${response.statusCode}');
      }

      if (response.bodyBytes.isEmpty) {
        throw Exception('模型文件为空');
      }

      await tempFile.writeAsBytes(response.bodyBytes, flush: true);

      if (file.existsSync()) {
        await file.delete();
      }

      await tempFile.rename(file.path);
    } catch (e) {
      if (tempFile.existsSync()) {
        await tempFile.delete();
      }
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null || modelUri.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error ?? '模型加载失败'),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: prepareModel, child: const Text('重新加载')),
          ],
        ),
      );
    }

    return ViewerWidget(
      //skyboxPath: 'packages/ui_model_viewer/assets/default_env_skybox.ktx',
      iblPath: 'packages/ui_model_viewer/assets/default_env_ibl.ktx',
      destroyEngineOnUnload: true,
      initial: const Center(child: CircularProgressIndicator()),
      initialCameraPosition: Vector3(0, 0, 2.5),
      onViewerAvailable: (viewer) async {
        final asset = await viewer.loadGltf(modelUri);
        await asset.transformToUnitCube();

        final current = await asset.getLocalTransform();
        final correction = Matrix4.rotationY(-math.pi / 2);
        await asset.setTransform(correction.multiplied(current));

      },
    );
  }

  String modelFileUri(File file) {
    if (Platform.isWindows) {
      final path = p.normalize(file.absolute.path).replaceAll(r'\', '/');
      // 适配 Thermion Windows URI 解析缺陷
      return 'file://$path';
    }

    // Android、Linux、macOS 使用标准 URI
    return Uri.file(file.path).toString();
  }
}
