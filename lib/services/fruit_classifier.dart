import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class FruitClassifier {
  late Interpreter _interpreter;
  late List<String> _labels;

  Future<void> load() async {
    _interpreter = await Interpreter.fromAsset(
      'assets/models/model_jenis_buah.tflite',
    );

    final labelsRaw =
    await rootBundle.loadString('assets/models/labels_jenis.txt');
    _labels = labelsRaw.split('\n').where((e) => e.isNotEmpty).toList();
  }

  Future<Map<String, dynamic>> predict(File imageFile) async {
    final input = await _preprocess(imageFile);

    final output =
    List.generate(1, (_) => List.filled(_labels.length, 0.0));

    _interpreter.run(input, output);

    final probs = output[0];

    int maxIndex = 0;
    double maxProb = probs[0];

    for (int i = 1; i < probs.length; i++) {
      if (probs[i] > maxProb) {
        maxProb = probs[i];
        maxIndex = i;
      }
    }

    return {
      "label": _labels[maxIndex],
      "confidence": maxProb,
      "probs": probs,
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
            (_) => List.generate(
          224,
              (_) => List.filled(3, 0.0),
        ),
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
