import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class LocalDemoStorage {
  final Future<Directory> Function() directory;

  const LocalDemoStorage({this.directory = getApplicationSupportDirectory});

  Future<File> _file() async {
    final folder = await directory();
    await folder.create(recursive: true);
    return File(
      '${folder.path}${Platform.pathSeparator}gramconnect-demo-v1.json',
    );
  }

  Future<Map<String, dynamic>?> read() async {
    final file = await _file();
    if (!await file.exists()) return null;
    return jsonDecode(await file.readAsString()) as Map<String, dynamic>;
  }

  Future<void> write(Map<String, Object?> data) async {
    final file = await _file();
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(jsonEncode(data), flush: true);
    await temporary.rename(file.path);
  }
}
