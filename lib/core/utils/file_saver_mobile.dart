import 'dart:typed_data';
import 'package:gal/gal.dart';

Future<void> saveImagePlatform(Uint8List bytes, String fileName) async {
  await Gal.putImageBytes(bytes, name: fileName);
}
