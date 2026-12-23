import '../app_route.dart';

class HomeRoutes {
  static const AppRoute home = AppRoute(
    name: 'home',
    path: '/home',
    fullPath: '/home',
  );

  static final AppRoute search = AppRoute(
    name: 'search',
    path: 'search',
    fullPath: '${home.fullPath}/search',
  );

  /// [search], opening its filter sheet straight away when [filters], and
  /// already narrowed to [categoryId] when given.
  static String searchLocation({bool filters = false, String? categoryId}) =>
      Uri(
        path: search.fullPath,
        queryParameters: {if (filters) 'filters': '1', 'category': ?categoryId},
      ).toString();
}
