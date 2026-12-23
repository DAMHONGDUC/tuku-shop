import 'package:tuku_shop/src/core/core.dart';
import 'package:material_ui/material_ui.dart';

class NotificationCategoryModel {
  final String? name;
  final String? description;
  final IconData? icon;
  final NotificationCategoryType? type;
  final int? numOfNotifications;

  const NotificationCategoryModel({
    this.name,
    this.description,
    this.icon,
    this.type,
    this.numOfNotifications,
  });
}
