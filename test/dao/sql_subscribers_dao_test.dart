import 'package:flutter_test/flutter_test.dart';
import 'package:flood_monitoring/dao/mysql/sql_subscribers_dao.dart';
import 'package:flood_monitoring/models/subscriber.dart';
import 'package:mysql_client/mysql_client.dart';

// Mock connection that returns realistic data
class MockMySQLConnection implements MySQLConnection {
  @override
  Future<IResultSet> execute(String sql, [Map<String, dynamic>? params, bool? iterable = false]) async {
    if (sql.contains('SELECT * FROM subscribers')) {
      return MockResultSet.withRows([
        MockResultSetRow({
          'id': '1',
          'fullName': 'John Doe',
          'age': '30',
          'gender': 'Male',
          'address': '123 Main St',
          'phoneNumber': '1234567890',
          'registeredDate': '2023-01-01',
        }),
        MockResultSetRow({
          'id': '2',
          'fullName': 'Jane Smith',
          'age': '25',
          'gender': 'Female',
          'address': '456 Oak Ave',
          'phoneNumber': '0987654321',
          'registeredDate': '2023-01-02',
        }),
      ]);
    } else if (sql.contains("SELECT phoneNumber FROM subscribers WHERE viaSMS = 'Yes' AND viaApp = 'No'")) {
      return MockResultSet.withRows([
        MockResultSetRow({'phoneNumber': '0987654321'}),
      ]);
    } else if (sql.contains("SELECT phoneNumber FROM subscribers WHERE viaApp = 'Yes'")) {
      return MockResultSet.withRows([
        MockResultSetRow({'phoneNumber': '1234567890'}),
      ]);
    } else if (sql.contains("SELECT phoneNumber FROM subscribers WHERE viaSMS = 'Yes'")) {
      return MockResultSet.withRows([
        MockResultSetRow({'phoneNumber': '1234567890'}),
        MockResultSetRow({'phoneNumber': '0987654321'}),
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
  late SqlSubscribersDAO dao;
  late MockMySQLConnection mockConn;

  setUp(() {
    mockConn = MockMySQLConnection();
    dao = SqlSubscribersDAO(getConnection: () async => mockConn);
  });

  group('SqlSubscribersDAO', () {
    test('insertToMySQL should complete without error', () async {
      final subscriber = Subscriber(
        id: '1',
        name: 'Test User',
        age: '30',
        gender: 'Male',
        phone: '1234567890',
        address: 'Test Address',
        registeredDate: '2023-01-01',
        viaSMS: 'Yes',
        viaApp: 'No',
      );

      await expectLater(dao.insertToMySQL(subscriber), completes);
    });

    test('addSubscriber should complete without error', () async {
      final subscriber = Subscriber(
        id: '1',
        name: 'Test User',
        age: '30',
        gender: 'Male',
        phone: '1234567890',
        address: 'Test Address',
        registeredDate: '2023-01-01',
        viaSMS: 'Yes',
        viaApp: 'No',
      );

      await expectLater(dao.addSubscriber(subscriber), completes);
    });

    test('deleteSubscriber should complete without error', () async {
      await expectLater(dao.deleteSubscriber('1'), completes);
    });

    test('countSubscribers should return correct count', () async {
      final count = await dao.countSubscribers();

      expect(count, 2);
    });

    test('fetchSubscribers should return list of subscriber maps', () async {
      final subscribers = await dao.fetchSubscribers();

      expect(subscribers, isA<List<Map<String, String?>>>());
      expect(subscribers.length, 2);
      expect(subscribers[0]['fullName'], 'John Doe');
      expect(subscribers[0]['age'], '30');
      expect(subscribers[1]['fullName'], 'Jane Smith');
      expect(subscribers[1]['phoneNumber'], '0987654321');
    });

    test('fetchPhoneNumbers should return list of phone numbers', () async {
      final numbers = await dao.fetchPhoneNumbers();

      expect(numbers, ['1234567890', '0987654321']);
    });

    test('fetchAppSubscriberPhoneNumbers should return app subscriber phone numbers', () async {
      final numbers = await dao.fetchAppSubscriberPhoneNumbers();

      expect(numbers, ['1234567890']);
    });

    test('fetchSmsOnlySubscriberPhoneNumbers should return SMS-only subscriber phone numbers', () async {
      final numbers = await dao.fetchSmsOnlySubscriberPhoneNumbers();

      expect(numbers, ['0987654321']);
    });
  });
}