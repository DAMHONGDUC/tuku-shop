import '../app_route.dart';

/// The address book, pushed above the tabs.
class AddressRoutes {
  static const AppRoute addresses = AppRoute(
    name: 'addresses',
    path: '/addresses',
    fullPath: '/addresses',
  );

  static const AppRoute addressForm = AppRoute(
    name: 'address-form',
    path: 'form',
    fullPath: '/addresses/form',
  );

  /// The address book in pick mode: pops with the chosen address id.
  static String pickLocation({String? selectedId}) => Uri(
    path: addresses.fullPath,
    queryParameters: {'pick': '1', 'selected': ?selectedId},
  ).toString();
}
