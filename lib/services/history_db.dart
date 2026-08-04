import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';

import '../models/history_item.dart';

class HistoryDB {
  static const String _fileName = "history.json";

  // ===== FILE HANDLER =====
  static Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File("${dir.path}/$_fileName");
  }

  // ===== LOAD =====
  static Future<List<HistoryItem>> load() async {
    try {
      final file = await _getFile();
      if (!file.existsSync()) return [];

      final content = await file.readAsString();
      final List data = jsonDecode(content);

      return data
          .map((e) => HistoryItem.fromMap(e))
          .toList()
          .cast<HistoryItem>();
    } catch (e) {
      return [];
    }
  }

  // ===== INSERT =====
  static Future<void> insert(HistoryItem item) async {
    final file = await _getFile();
    final history = await load();

    history.insert(0, item); // terbaru di atas

    final jsonData = history.map((e) => e.toMap()).toList();
    await file.writeAsString(jsonEncode(jsonData));
  }

  // ===== CLEAR =====
  static Future<void> clear() async {
    final file = await _getFile();
    if (file.existsSync()) {
      await file.delete();
    }
  }
}
