import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:tuku_shop/src/core/core.dart';

import '../chat_list_screen.dart';

/// The Chat tab.
class ChatListStack {
  static final List<GoRoute> routes = [
    AppGoRoute(
      path: ChatRoutes.chats.path,
      name: ChatRoutes.chats.name,
      builder: (BuildContext context, GoRouterState state) {
        return const ChatListScreen();
      },
    ),
  ];
}
