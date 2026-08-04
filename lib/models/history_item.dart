class HistoryItem {
  final String imagePath;

  final String fruit;
  final double fruitConfidence;

  final String ripeness;
  final double ripenessConfidence;

  final DateTime createdAt;

  HistoryItem({
    required this.imagePath,
    required this.fruit,
    required this.fruitConfidence,
    required this.ripeness,
    required this.ripenessConfidence,
    required this.createdAt,
  });

  // Untuk simpan ke database
  Map<String, dynamic> toMap() {
    return {
      'imagePath': imagePath,
      'fruit': fruit,
      'fruitConfidence': fruitConfidence,
      'ripeness': ripeness,
      'ripenessConfidence': ripenessConfidence,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Untuk ambil dari database
  factory HistoryItem.fromMap(Map<String, dynamic> map) {
    return HistoryItem(
      imagePath: map['imagePath'],
      fruit: map['fruit'],
      fruitConfidence: map['fruitConfidence'],
      ripeness: map['ripeness'],
      ripenessConfidence: map['ripenessConfidence'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
