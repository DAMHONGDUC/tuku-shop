import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:tuku_shop/src/core/core.dart';

import '../chat_thread_screen.dart';

/// One thread, above the tabs.
class ChatThreadStack {
  static final List<GoRoute> routes = [
    AppGoRoute(
      path: ChatRoutes.thread.path,
      name: ChatRoutes.thread.name,
      parentNavigatorKey: kRootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) {
        return ChatThreadScreen(
          peerId: state.uri.queryParameters['peer'] ?? ChatRoutes.supportPeerId,
        );
      },
    ),
  ];
}
