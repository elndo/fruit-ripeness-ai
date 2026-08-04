import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/fruit_classifier.dart';
import '../services/ripeness_classifier.dart';
import '../services/history_db.dart';
import '../models/history_item.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ImagePicker _picker = ImagePicker();

  final FruitClassifier _fruitClassifier = FruitClassifier();
  final RipenessClassifier _ripenessClassifier = RipenessClassifier();

  File? _image;
  bool _loading = false;

  String? _fruitLabel;
  double? _fruitConf;

  String? _ripenessLabel;
  double? _ripenessConf;

  @override
  void initState() {
    super.initState();
    _initModels();
  }

  Future<void> _initModels() async {
    await _fruitClassifier.load();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 90);
    if (picked == null) return;

    setState(() {
      _image = File(picked.path);
      _loading = true;
      _fruitLabel = null;
      _ripenessLabel = null;
    });

    await _runInference(_image!);
  }

  Future<void> _runInference(File image) async {
    try {
      final fruitResult = await _fruitClassifier.predict(image);
      final fruit = fruitResult['label'] as String;
      final fruitConf = fruitResult['confidence'] as double;

      await _ripenessClassifier.load(fruit);
      final ripeResult = await _ripenessClassifier.predict(image);

      final ripeLabel = ripeResult['label'] as String;
      final ripeConf = ripeResult['confidence'] as double;

      await HistoryDB.insert(
        HistoryItem(
          imagePath: image.path,
          fruit: fruit,
          fruitConfidence: fruitConf,
          ripeness: ripeLabel,
          ripenessConfidence: ripeConf,
          createdAt: DateTime.now(),
        ),
      );

      setState(() {
        _fruitLabel = fruit;
        _fruitConf = fruitConf;
        _ripenessLabel = ripeLabel;
        _ripenessConf = ripeConf;
        _loading = false;
      });
    } catch (e) {
      debugPrint("Inference error: $e");
      setState(() => _loading = false);
    }
  }

  Widget _confidenceText(double v) {
    return Text(
      "${(v * 100).toStringAsFixed(1)}%",
      style: const TextStyle(fontSize: 14, color: Colors.black54),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(

        title: const Text(
          "Fruit Ripeness AI",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: Colors.orange,
          ),
        ),
        centerTitle: true,


        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.pushNamed(context, '/history');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: _image == null
                    ? Container(
                  height: 220,
                  width: double.infinity,
                  color: Colors.grey.shade300,
                  child: const Center(
                    child: Text(
                      "Belum ada gambar",
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                )
                    : Image.file(
                  _image!,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 24),

            if (_loading) const CircularProgressIndicator(),

            if (!_loading && _fruitLabel != null) ...[
              Card(
                color: Colors.green.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.eco),
                          SizedBox(width: 8),
                          Text(
                            "Jenis Buah",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _fruitLabel!,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      _confidenceText(_fruitConf!),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Card(
                color: Colors.green.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.check_circle),
                          SizedBox(width: 8),
                          Text(
                            "Kematangan",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _ripenessLabel!,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      _confidenceText(_ripenessConf!),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 30),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.camera_alt),
                    label: const Text("Kamera"),
                    onPressed: () => _pickImage(ImageSource.camera),
                    style: ElevatedButton.styleFrom(
                      padding:
                      const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.photo),
                    label: const Text("Galeri"),
                    onPressed: () => _pickImage(ImageSource.gallery),
                    style: ElevatedButton.styleFrom(
                      padding:
                      const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
