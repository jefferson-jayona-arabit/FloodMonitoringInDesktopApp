import 'package:flood_monitoring/dao/mysql/water_level_dao.dart';
import 'package:flood_monitoring/models/water_level_data.dart';

class WaterLevelServiceSQL {
  final WaterLevelDao dao = WaterLevelDao();

  Future<void> syncWaterLevelFromFirebase(
    WaterLevelDataPoint waterLevel,
    String id,
  ) async {
    if (id.isEmpty &&
        waterLevel.level.toString().isEmpty &&
        waterLevel.status.isEmpty &&
        waterLevel.time.isEmpty &&
        waterLevel.timestamp.isEmpty) {
      return;
    }

    final mappedWaterLevel = WaterLevelDataPoint(
      id: id,
      level: waterLevel.level,
      status: waterLevel.status,
      time: waterLevel.time,
      timestamp: waterLevel.timestamp,
    );
    await dao.insertToMySQL(mappedWaterLevel, id);
  }

  Future<List<WaterLevelDataPoint>> getWaterLevel(DateTime startDate, DateTime endDate) async {
    final list = await dao.fetchWaterLevel(startDate, endDate);

    if (list.isEmpty) {
      return [];
    }

    List<WaterLevelDataPoint> waterLevel = list
        .map(
          (data) => WaterLevelDataPoint.fromMap({
            'level': double.parse(data['level'] ?? ''),
            'status': data['status'],
            'timestamp': data['timestamp'],
          }),
        )
        .toList();
    return waterLevel;
  }
}
