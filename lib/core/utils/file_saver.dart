import 'dart:typed_data';
import 'file_saver_mobile.dart'
    if (dart.library.js_interop) 'file_saver_web.dart';

class FileSaver {
  static Future<void> saveImage(Uint8List bytes, String fileName) async {
    await saveImagePlatform(bytes, fileName);
  }
}
