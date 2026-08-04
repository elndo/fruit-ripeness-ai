import 'dart:typed_data';
import 'package:image/image.dart' as img;

Float32List preprocessImageFloat32(Uint8List rawBytes) {
  img.Image? image = img.decodeImage(rawBytes);
  image = img.copyResize(image!, width: 224, height: 224);

  final Float32List input = Float32List(224 * 224 * 3);
  int index = 0;

  for (int y = 0; y < 224; y++) {
    for (int x = 0; x < 224; x++) {
      final p = image.getPixel(x, y);
      input[index++] = p.r.toDouble() / 255.0;
      input[index++] = p.g.toDouble() / 255.0;
      input[index++] = p.b.toDouble() / 255.0;
    }
  }

  return input;
}
