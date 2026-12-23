import 'package:equatable/equatable.dart';

/// One route's names: its segment, and the full location to go to.
class AppRoute extends Equatable {
  const AppRoute({
    required this.name,
    required this.path,
    required this.fullPath,
  });

  final String name;

  /// The segment under the parent route, such as `my-order`.
  final String path;

  /// The whole location, such as `/profile/my-order`.
  final String fullPath;

  @override
  List<Object?> get props => <Object?>[path, name, fullPath];
}
