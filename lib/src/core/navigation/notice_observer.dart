import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// Clears the notice when a page opens: it speaks of the page being left, and its action (Undo, View cart) belongs there.
class NoticeObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route is PageRoute<dynamic>) SDNotice.dismiss();
  }
}
