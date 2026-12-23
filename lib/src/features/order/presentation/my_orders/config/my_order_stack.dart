import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/order/presentation/order_detail/order_detail_screen.dart';

import '../my_orders_screen.dart';

/// Child routes of the Profile tab, shown above the tabs.
class MyOrderStack {
  static final List<GoRoute> routes = [
    AppGoRoute(
      path: MyOrderRoutes.myOrder.path,
      name: MyOrderRoutes.myOrder.name,
      // Above the tabs: detail screens never show the bottom bar.
      parentNavigatorKey: kRootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) {
        final index = int.tryParse(state.uri.queryParameters['status'] ?? '');
        return MyOrdersScreen(
          initialStatus: index == null ? null : OrderStatusExt.fromIndex(index),
        );
      },
      routes: <RouteBase>[
        AppGoRoute(
          path: MyOrderRoutes.myOrderDetail.path,
          name: MyOrderRoutes.myOrderDetail.name,
          parentNavigatorKey: kRootNavigatorKey,
          builder: (BuildContext context, GoRouterState state) {
            return OrderDetailScreen(
              orderId: state.uri.queryParameters['id'] ?? '',
            );
          },
        ),
      ],
    ),
  ];

  /// Routes above the tabs.
  static final List<GoRoute> rootRoutes = [
    AppGoRoute(
      path: MyOrderRoutes.orderDetail.path,
      name: MyOrderRoutes.orderDetail.name,
      parentNavigatorKey: kRootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) {
        return OrderDetailScreen(
          orderId: state.uri.queryParameters['id'] ?? '',
        );
      },
    ),
  ];
}
