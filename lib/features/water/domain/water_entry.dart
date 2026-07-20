class WaterEntry {
  final String id;
  final DateTime dateTime;
  final int amountMl;

  WaterEntry({required this.id, required this.dateTime, required this.amountMl});

  Map<String, dynamic> toMap() => {'id': id, 'dateTime': dateTime.toIso8601String(), 'amountMl': amountMl};

  factory WaterEntry.fromMap(Map map) => WaterEntry(
        id: map['id'] as String,
        dateTime: DateTime.parse(map['dateTime'] as String),
        amountMl: map['amountMl'] as int,
      );
}
