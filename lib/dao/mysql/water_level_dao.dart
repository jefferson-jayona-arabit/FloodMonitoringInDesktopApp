import 'package:flood_monitoring/dao/mysql_connection.dart';
import 'package:flood_monitoring/models/water_level_data.dart';
import 'package:intl/intl.dart';
import 'package:mysql_client/mysql_client.dart';

class WaterLevelDao {
  final Future<MySQLConnection> Function() _getConnection;

  WaterLevelDao({Future<MySQLConnection> Function()? getConnection})
      : _getConnection = getConnection ?? MySQLService.getConnection;
      
  Future<void> insertToMySQL(WaterLevelDataPoint waterLevel, String id) async {
    final conn = await _getConnection();

    try {
      await conn.execute(
        'INSERT INTO water_level_data (id, level, hour, status, timestamp) '
        'VALUES (:id, :level, :hour, :status, :timestamp)'
        'ON DUPLICATE KEY UPDATE '
        'id = VALUES(id), level = VALUES(level), hour = VALUES(hour), '
        'status = VALUES(status), timestamp = VALUES(timestamp)',
        {
          'id': id,
          'level': waterLevel.level,
          'hour': waterLevel.time,
          'status': waterLevel.status,
          'timestamp': waterLevel.timestamp,
        },
      );
    } catch (e) {
      print('Error inserting water level data: $e');
      throw Exception(
        'There is an error while inserting water level. Try again later.',
      );
    } finally {
      await conn.close();
    }
  }

  Future<List<Map<String, String?>>> fetchWaterLevel(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final conn = await _getConnection();

    try {
      final result = await conn.execute(
        "SELECT level, status, timestamp FROM water_level_data "
        "WHERE STR_TO_DATE(timestamp, '%Y-%m-%dT%H:%i:%sZ') BETWEEN :start AND :end "
        "ORDER BY timestamp ASC",
        {
          "start": DateFormat('yyyy-MM-dd 00:00:00').format(startDate),
          "end": DateFormat('yyyy-MM-dd 23:59:59').format(endDate),
        },
      );

      List<Map<String, String?>> waterLevel = result.rows.map((row) {
        return {
          'level': row.colByName('level')?.toString(),
          'status': row.colByName('status')?.toString(),
          'timestamp': row.colByName('timestamp')?.toString(),
        };
      }).toList();
      return waterLevel;
    } catch (e) {
      print("Error fetching data.");
      rethrow;
    } finally {
      await conn.close();
    }
  }
}
