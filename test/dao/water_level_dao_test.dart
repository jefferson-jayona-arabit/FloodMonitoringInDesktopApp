import 'package:flutter_test/flutter_test.dart';
import 'package:flood_monitoring/dao/mysql/water_level_dao.dart';
import 'package:flood_monitoring/models/water_level_data.dart';
import 'package:mysql_client/mysql_client.dart';

// Mock connection that returns realistic data
class MockMySQLConnection implements MySQLConnection {
  @override
  Future<IResultSet> execute(String sql, [Map<String, dynamic>? params, bool? iterable = false]) async {
    if (sql.contains('SELECT level, status, timestamp FROM water_level_data')) {
      return MockResultSet.withRows([
        MockResultSetRow({
          'level': '10.5',
          'status': 'Normal',
          'timestamp': '2023-01-01T12:00:00Z',
        }),
        MockResultSetRow({
          'level': '12.3',
          'status': 'Warning',
          'timestamp': '2023-01-01T13:00:00Z',
        }),
      ]);
    }
    return MockResultSet.withRows([]);
  }

  @override
  Future<void> close() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockResultSet implements IResultSet {
  final List<ResultSetRow> _rows;

  MockResultSet.withRows(this._rows);

  @override
  List<ResultSetRow> get rows => _rows;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockResultSetRow implements ResultSetRow {
  final Map<String, dynamic> _data;

  MockResultSetRow(this._data);

  @override
  String? colByName(String name) => _data[name]?.toString();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late WaterLevelDao dao;
  late MockMySQLConnection mockConn;

  setUp(() {
    mockConn = MockMySQLConnection();
    dao = WaterLevelDao(getConnection: () async => mockConn);
  });

  group('WaterLevelDao', () {
    test('insertToMySQL should complete without error', () async {
      final waterLevel = WaterLevelDataPoint(
        id: '1',
        level: 10.5,
        time: '12:00',
        status: 'Normal',
        timestamp: '2023-01-01T12:00:00Z',
      );

      await expectLater(dao.insertToMySQL(waterLevel, '1'), completes);
    });

    test('fetchWaterLevel should return list of water level data maps', () async {
      final startDate = DateTime(2023, 1, 1);
      final endDate = DateTime(2023, 1, 2);

      final data = await dao.fetchWaterLevel(startDate, endDate);

      expect(data, isA<List<Map<String, String?>>>());
      expect(data.length, 2);
      expect(data[0]['level'], '10.5');
      expect(data[0]['status'], 'Normal');
      expect(data[0]['timestamp'], '2023-01-01T12:00:00Z');
      expect(data[1]['level'], '12.3');
      expect(data[1]['status'], 'Warning');
    });
  });
}