import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Size of the photo, turned [turns] quarter turns, scaled so it just covers
/// a square of [side].
Size avatarCoverSize(Size image, int turns, double side) {
  final turned = turns.isOdd ? Size(image.height, image.width) : image;
  final k = side / math.min(turned.width, turned.height);
  return Size(turned.width * k, turned.height * k);
}

/// The photo centered in the square, at its smallest zoom.
Matrix4 avatarCenteredTransform(Size cover, double side) =>
    Matrix4.translationValues(-(cover.width - side) / 2, -(cover.height - side) / 2, 0);

/// [m] zoomed to [scale] around the square's center, kept inside the photo so
/// no empty corner shows.
Matrix4 avatarZoomTransform(Matrix4 m, double scale, Size cover, double side) {
  final factor = scale / m.getMaxScaleOnAxis();
  final c = side / 2;
  final next = Matrix4.translationValues(c, c, 0)
    ..multiply(Matrix4.diagonal3Values(factor, factor, 1))
    ..multiply(Matrix4.translationValues(-c, -c, 0))
    ..multiply(m);
  final t = next.getTranslation();
  next.setTranslationRaw(
    t.x.clamp(side - cover.width * scale, 0).toDouble(),
    t.y.clamp(side - cover.height * scale, 0).toDouble(),
    0,
  );
  return next;
}

/// The square under [key] as a PNG of [pixels] × [pixels].
Future<Uint8List> captureAvatarSquare(GlobalKey key, double side, {int pixels = 512}) async {
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: pixels / side);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}
