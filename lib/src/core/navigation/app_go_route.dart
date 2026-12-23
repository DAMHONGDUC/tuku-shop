import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A [GoRoute] whose page moves the way `AppTheme.pageTransitionsTheme` says.
///
/// go_router looks for the SDK's `MaterialApp` to pick a page; this app's comes from material_ui, so the page is named here.
class AppGoRoute extends GoRoute {
  AppGoRoute({
    required super.path,
    required String super.name,
    required Widget Function(BuildContext context, GoRouterState state)
    super.builder,
    super.routes,
    super.parentNavigatorKey,
  }) : super(
         pageBuilder: (BuildContext context, GoRouterState state) =>
             MaterialPage<Object?>(
               key: state.pageKey,
               child: builder(context, state),
             ),
       );
}
