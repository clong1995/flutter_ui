import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart';
import 'package:ui_pick_file/src/picker.dart';
import 'package:ui_pick_file/ui_pick_file.dart' show PickerFile;

class UiPickFile {
  new _();

  //单选任意单文件
  static Future<PickerFile?> single({List<String>? allowedExtensions}) async {
    final result = await FilePicker.pickFiles(
      type: allowedExtensions == null ? FileType.any : FileType.custom,
      allowedExtensions: allowedExtensions,
    );
    final xf = result.first.xFile;
    return await pickerFile(xf);
  }

  //多选任意文件
  static Future<List<PickerFile>?> multiple({
    int? limit,
    List<String>? allowedExtensions,
  }) async {
    final result = await FilePicker.pickFiles(
      type: allowedExtensions == null ? FileType.any : FileType.custom,
      allowedExtensions: allowedExtensions,
    );
    final l = <PickerFile>[];
    for (final file in result) {
      l.add(await pickerFile(file.xFile));
    }
    return l;
  }

  //选择任意目录
  static Future<Uri?> dir() async {
    return await FilePicker.pickDirectory();
  }

  //保存任意文件
  static Future<String?> save({
    required Uint8List bytes,
    required String fileName,
    String? dialogTitle,
  }) async {
    final p = await FilePicker.saveFile(
      dialogTitle: dialogTitle,
      fileName: fileName,
      bytes: bytes,
    );
    return p?.path;
  }

  static Future<String?> saveUrl({
    required String url,
    required String fileName,
    String? dialogTitle,
  }) async {
    final bytes = await readBytes(Uri.parse(url));
    return save(bytes: bytes, fileName: fileName, dialogTitle: dialogTitle);
  }
}
