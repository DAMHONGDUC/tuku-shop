import '../app_route.dart';

class ProfileRoutes {
  static const AppRoute profile = AppRoute(
    name: 'profile',
    path: '/profile',
    fullPath: '/profile',
  );

  static const AppRoute editProfile = AppRoute(
    name: 'edit-profile',
    path: 'edit',
    fullPath: '/profile/edit',
  );
}
