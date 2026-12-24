import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/utils/path_utils.dart';

class LocalFileStore {
  Future<Directory> _root() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'media'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<String> saveCopy(String sourcePath, {required String prefix}) async {
    final root = await _root();
    final ext = PathUtils.extensionOf(sourcePath);
    final name = '${prefix}_${DateTime.now().millisecondsSinceEpoch}$ext';
    final dest = p.join(root.path, name);
    await File(sourcePath).copy(dest);
    return dest;
  }

  Future<void> deleteIfExists(String? path) async {
    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
