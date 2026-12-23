import 'package:tuku_shop/src/core/core.dart';
import 'package:material_ui/material_ui.dart';

class NotificationCategory {
  final String name;
  final String description;
  final IconData icon;
  final NotificationCategoryType type;
  final int numOfNotifications;

  NotificationCategory({
    required this.name,
    required this.description,
    required this.icon,
    required this.type,
    required this.numOfNotifications,
  });
}
