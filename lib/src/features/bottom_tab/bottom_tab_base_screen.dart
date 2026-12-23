import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/chat/presentation/chat_badge/chat_unread_controller.dart';
import 'package:tuku_shop/src/features/notification/presentation/notification_badge/notification_badge_controller.dart';

/// The five tabs under the floating bar (Shopee order: shop, browse,
/// chat, alerts, me). Cart and Favorites are full
/// screens: the cart opens from every app bar, Favorites from Profile.
class BottomTabBaseScreen extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const BottomTabBaseScreen({super.key, required this.navigationShell});

  void _onSelected(int index) {
    // It speaks of the tab being left, and could cover this one.
    SDNotice.dismiss();
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final unread = context.watch<NotificationBadgeController>().state;
    final unreadChats = context.watch<ChatUnreadController>().state;

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: SDDimension.gutter),
          child: SDGlassTabBar(
            showLabels: true,
            selected: navigationShell.currentIndex,
            onSelect: _onSelected,
            tabs: <SDGlassTab>[
              SDGlassTab(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home_rounded,
                label: loc.nav_home,
              ),
              SDGlassTab(
                icon: Icons.grid_view_outlined,
                selectedIcon: Icons.grid_view_rounded,
                label: loc.nav_categories,
              ),
              SDGlassTab(
                icon: Icons.chat_bubble_outline_rounded,
                selectedIcon: Icons.chat_bubble_rounded,
                label: loc.nav_chat,
                badge: unreadChats,
              ),
              SDGlassTab(
                icon: Icons.notifications_none_rounded,
                selectedIcon: Icons.notifications_rounded,
                label: loc.nav_notifications,
                badge: unread,
              ),
              SDGlassTab(
                icon: Icons.person_outline_rounded,
                selectedIcon: Icons.person_rounded,
                label: loc.nav_profile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
