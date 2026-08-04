import 'dart:io';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class RipenessClassifier {
  late Interpreter _interpreter;
  late List<String> _labels;

  Future<void> load(String fruit) async {
    _interpreter = await Interpreter.fromAsset(
      'assets/models/${fruit}_kematangan.tflite',
    );

    final raw = await rootBundle
        .loadString('assets/models/labels_${fruit}_kematangan.txt');

    _labels = raw.split('\n').where((e) => e.isNotEmpty).toList();
  }

  Future<Map<String, dynamic>> predict(File imageFile) async {
    final input = await _preprocess(imageFile);

    // ⬅️ SIGMOID OUTPUT (1 value)
    final output = List.generate(1, (_) => [0.0]);

    _interpreter.run(input, output);

    final prob = output[0][0];
    final label = prob >= 0.5 ? _labels[1] : _labels[0];

    return {
      "label": label,
      "confidence": prob >= 0.5 ? prob : 1 - prob,
    };
  }

  Future<List<List<List<List<double>>>>> _preprocess(File file) async {
    final bytes = await file.readAsBytes();
    img.Image image = img.decodeImage(bytes)!;
    image = img.copyResize(image, width: 224, height: 224);

    final input = List.generate(
      1,
          (_) => List.generate(
        224,
            (_) => List.generate(224, (_) => List.filled(3, 0.0)),
      ),
    );

    for (int y = 0; y < 224; y++) {
      for (int x = 0; x < 224; x++) {
        final p = image.getPixel(x, y);
        input[0][y][x][0] = p.r / 255.0;
        input[0][y][x][1] = p.g / 255.0;
        input[0][y][x][2] = p.b / 255.0;
      }
    }

    return input;
  }

  void close() {
    _interpreter.close();
  }
}
