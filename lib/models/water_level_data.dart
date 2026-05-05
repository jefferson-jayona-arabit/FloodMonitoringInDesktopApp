class WaterLevelDataPoint {
  final String id;
  final String time;
  final double level;
  final String status;
  final String timestamp;

  WaterLevelDataPoint({
    required this.id,
    required this.time,
    required this.level,
    required this.status,
    required this.timestamp,
  });

  factory WaterLevelDataPoint.fromMap(Map<String, dynamic> map) {
    return WaterLevelDataPoint(
      id: map['id'] ?? '',
      time: map['hour'] ?? '',
      level: (map['level'] ?? 0).toDouble(),
      status: map['status'] ?? '',
      timestamp: map['timestamp'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'hour': time,
      'level': level,
      'status': status,
      'timestamp': timestamp,
    };
  }
}
