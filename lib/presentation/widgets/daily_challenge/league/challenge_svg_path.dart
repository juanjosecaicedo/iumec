import 'dart:ui';

/// Reads the small subset of SVG path data the emblems use: absolute M, L,
/// H, V, C and Z.
Path parseSvgPath(String data) {
  final path = Path();
  final tokens = RegExp(r'[MLHVCZ]|-?\d*\.?\d+').allMatches(data).map((m) => m.group(0)!).toList();
  var i = 0;
  var command = 'M';
  var x = 0.0, y = 0.0;
  double next() => double.parse(tokens[i++]);

  while (i < tokens.length) {
    if (RegExp(r'[MLHVCZ]').hasMatch(tokens[i])) command = tokens[i++];
    switch (command) {
      case 'M':
        x = next();
        y = next();
        path.moveTo(x, y);
        command = 'L';
      case 'L':
        x = next();
        y = next();
        path.lineTo(x, y);
      case 'H':
        x = next();
        path.lineTo(x, y);
      case 'V':
        y = next();
        path.lineTo(x, y);
      case 'C':
        final c = [next(), next(), next(), next(), next(), next()];
        x = c[4];
        y = c[5];
        path.cubicTo(c[0], c[1], c[2], c[3], x, y);
      case 'Z':
        path.close();
        command = 'M';
    }
  }
  return path;
}
