import 'package:tuku_shop/src/features/notification/presentation/notifications/notifications_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:go_router/go_router.dart';

class NotificationsStack {
  static final List<GoRoute> routes = [
    AppGoRoute(
      path: NotificationsRoutes.notifications.path,
      name: NotificationsRoutes.notifications.name,
      builder: (BuildContext context, GoRouterState state) {
        return const NotificationScreen();
      },
      routes: <RouteBase>[],
    ),
  ];
}
