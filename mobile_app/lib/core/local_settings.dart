import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Choices from the design that the backend has no field for yet, so they are
/// kept on this device only. Later features (alerts, budgets) can use them.
class LocalSettings extends ChangeNotifier {
  static const _key = 'settings';
  final _storage = const FlutterSecureStorage();

  String lowBalanceLimit = '7000';
  String workType = 'Freelance design';
  bool pushNotifications = true;
  bool weeklySummary = false;
  bool warnOverdue = true; // shows the overdue warning on the home screen

  Future<void> load() async {
    try {
      final text = await _storage.read(key: _key);
      if (text == null) return;
      final json = jsonDecode(text);
      lowBalanceLimit = json['low_balance_limit'];
      workType = json['work_type'];
      pushNotifications = json['push_notifications'];
      weeklySummary = json['weekly_summary'];
      warnOverdue = json['warn_overdue'];
    } catch (e) {
      debugPrint('Using the default settings: $e');
    }
  }

  Future<void> save() async {
    notifyListeners(); // update the screens right away
    try {
      await _storage.write(
        key: _key,
        value: jsonEncode({
          'low_balance_limit': lowBalanceLimit,
          'work_type': workType,
          'push_notifications': pushNotifications,
          'weekly_summary': weeklySummary,
          'warn_overdue': warnOverdue,
        }),
      );
    } catch (e) {
      debugPrint('Settings were not saved: $e');
    }
  }
}
