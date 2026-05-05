import 'package:flood_monitoring/services/warning_service/app_notification_service.dart';
import 'package:flood_monitoring/services/warning_service/gsm_module_service.dart';
import 'package:flood_monitoring/services/warning_service/send_sms_service.dart';
import 'package:flutter/material.dart';

class SendWarningController with ChangeNotifier {
  String _alertStatusMessage = '';
  bool _isLoading = false;

  String get alertStatusMessage => _alertStatusMessage;
  bool get isLoading => _isLoading;

  final SendSmsService _smsService = SendSmsService();

  Future<void> sendWarningAlert({
    required String message,
    required String recipients,
  }) async {
    if (message.trim().isEmpty) {
      _alertStatusMessage = 'Please enter a message.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _alertStatusMessage = 'Sending SMS...';
    notifyListeners();

    try {
      List<String> numbers = recipients
          .split(',')
          .map((e) => e.trim())
          .toList();

      await Future.wait(numbers.map((n) => _smsService.sendSms(message, n)));

      _alertStatusMessage = 'All SMS messages sent successfully.';
    } catch (e) {
      _alertStatusMessage = 'Failed to send SMS: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendWarningAlertGSM({
    required String message,
    required String recipients,
    required GsmSender gsmSender,
  }) async {
    if (message.trim().isEmpty) {
      _alertStatusMessage = 'Please enter a message.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _alertStatusMessage = 'Sending SMS...';
    notifyListeners();

    try {
      List<String> numbers = recipients
          .split(',')
          .map((e) => e.trim())
          .toList();

      for(String number in numbers ) {
        await gsmSender.sendMessage(number, message);
      }

      _alertStatusMessage = 'All SMS messages sent successfully.';
    } catch (e) {
      _alertStatusMessage = 'Failed to send SMS: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> appNotification() async {
    _isLoading = true;
    _alertStatusMessage = 'Sending app notification...';
    notifyListeners();

    try {
      await AppNotificationService().sendToAllUsers(
        title: 'Flood Warning Alert',
        body: 'Message from MDRRMO Banate. Click to view',
        data: {'click_action': 'FLUTTER_NOTIFICATION_CLICK', 'screen': 'updates'},
      );
      _alertStatusMessage = 'App notification sent successfully.';
    } catch (e) {
      _alertStatusMessage = 'Failed to send app notification: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
