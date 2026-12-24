import 'package:path/path.dart' as p;

class PathUtils {
  static String extensionOf(String filePath) {
    final ext = p.extension(filePath).toLowerCase();
    if (ext.isEmpty) return '.jpg';
    return ext;
  }

  static String mimeTypeOf(String filePath) {
    switch (extensionOf(filePath)) {
      case '.png':
        return 'image/png';
      case '.webp':
        return 'image/webp';
      case '.heic':
        return 'image/heic';
      case '.heif':
        return 'image/heif';
      default:
        return 'image/jpeg';
    }
  }
}
