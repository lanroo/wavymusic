import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  late final SharedPreferences _prefs;
  bool _initialized = false;
  final String _notificationsKey = 'notifications';

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
  }

  Future<void> clearNotifications() async {
    await _prefs.remove(_notificationsKey);
  }

  Future<void> handleNotificationAction(BuildContext context, NotificationType type, String userId) async {
    switch (type) {
      case NotificationType.follow:
        Navigator.pushNamed(context, '/profile', arguments: userId);
        break;
      case NotificationType.like:
      case NotificationType.music:
        Navigator.pushNamed(context, '/player', arguments: userId);
        break;
      case NotificationType.location:
        Navigator.pushNamed(context, '/map');
        break;
    }
  }
}

enum NotificationType {
  follow,
  like,
  music,
  location,
} 