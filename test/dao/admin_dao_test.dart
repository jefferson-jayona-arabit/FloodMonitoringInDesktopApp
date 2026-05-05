import 'package:flutter_test/flutter_test.dart';
import 'package:flood_monitoring/dao/mysql/admin_dao.dart';
import 'package:flood_monitoring/models/admin_registration.dart';
import 'package:mysql_client/mysql_client.dart';

class MockMySQLConnection implements MySQLConnection {
  @override
  Future<IResultSet> execute(String sql, [Map<String, dynamic>? params, bool? iterable = false]) async {
    if (sql.contains('SELECT') && sql.contains('WHERE username = :username')) {
      if (params?['username'] == 'existinguser') {
        return MockResultSet.withRows([
          MockResultSetRow({
            'id': '1',
            'username': 'existinguser',
            'fullName': 'Existing User',
            'email': 'existing@example.com',
            'phoneNumber': '1234567890',
            'password': 'hashedpassword',
          })
        ]);
      } else {
        return MockResultSet.withRows([]);
      }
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
  late AdminDAO adminDAO;
  late MockMySQLConnection mockConn;

  setUp(() {
    mockConn = MockMySQLConnection();
    adminDAO = AdminDAO(getConnection: () async => mockConn);
  });

  group('AdminDAO', () {
    test('createAdmin should complete without error', () async {
      final admin = AdminRegistration(
        id: '1',
        username: 'testuser',
        fullName: 'Test User',
        email: 'test@example.com',
        phoneNumber: '1234567890',
        password: 'password',
      );

      await expectLater(adminDAO.createAdmin(admin), completes);
    });

    test('getAdminByUsername should return admin when exists', () async {
      final result = await adminDAO.getAdminByUsername('existinguser');

      expect(result, isNotNull);
      expect(result!.id, '1');
      expect(result.username, 'existinguser');
      expect(result.fullName, 'Existing User');
      expect(result.email, 'existing@example.com');
      expect(result.phoneNumber, '1234567890');
      expect(result.password, 'hashedpassword');
    });

    test('getAdminByUsername should return null when admin does not exist', () async {
      final result = await adminDAO.getAdminByUsername('nonexistent');

      expect(result, isNull);
    });

    test('updateAdmin should complete without error', () async {
      final admin = AdminRegistration(
        id: '1',
        username: 'testuser',
        fullName: 'Updated User',
        email: 'updated@example.com',
        phoneNumber: '0987654321',
        password: 'newpassword',
      );

      await expectLater(adminDAO.updateAdmin(admin), completes);
    });

    test('updateAdmin should throw exception when id is null', () async {
      final admin = AdminRegistration(
        id: null,
        username: 'testuser',
        fullName: 'Test User',
        email: 'test@example.com',
        phoneNumber: '1234567890',
        password: 'password',
      );

      expect(() => adminDAO.updateAdmin(admin), throwsA(isA<Exception>()));
    });

    test('deleteAdmin should complete without error', () async {
      await expectLater(adminDAO.deleteAdmin('1'), completes);
    });
  });
}