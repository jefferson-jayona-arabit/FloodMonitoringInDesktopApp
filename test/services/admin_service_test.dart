import 'package:flutter_test/flutter_test.dart';
import 'package:flood_monitoring/services/mysql_services/admin_service.dart';
import 'package:flood_monitoring/models/admin_registration.dart';

void main() {
  late AdminService adminService;

  setUp(() {
    adminService = AdminService();
  });

  group('AdminService', () {
    test('registerAdmin should complete without error', () async {
      final admin = AdminRegistration(
        id: '1',
        username: 'testuser',
        fullName: 'Test User',
        email: 'test@example.com',
        phoneNumber: '1234567890',
        password: 'password',
      );

      await expectLater(adminService.registerAdmin(admin), completes);
    });

    test('login should return false for non-existent user', () async {
      final result = await adminService.login('nonexistent', 'password');
      expect(result, false);
    });

    test('getAdminByUsername should return null for non-existent user', () async {
      final result = await adminService.getAdminByUsername('nonexistent');
      expect(result, isNull);
    });

    test('updateAdmin should complete without error', () async {
      final admin = AdminRegistration(
        id: '1',
        username: 'testuser',
        fullName: 'Updated User',
        email: 'updated@example.com',
        phoneNumber: '0987654321',
        password: 'hashedpassword',
      );

      await expectLater(adminService.updateAdmin(admin), completes);
    });

    test('deleteAdmin should complete without error', () async {
      await expectLater(adminService.deleteAdmin('1'), completes);
    });

    test('getAdminNameByUsername should return null for non-existent user', () async {
      final result = await adminService.getAdminNameByUsername('nonexistent');
      expect(result, isNull);
    });
  });
}