import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/auth/presentation/register/register_screen.dart';

import '../login_screen.dart';

class LoginStack {
  static final List<GoRoute> routes = [
    AppGoRoute(
      path: LoginRoutes.login.path,
      name: LoginRoutes.login.name,
      builder: (BuildContext context, GoRouterState state) {
        return const LoginScreen();
      },
    ),
    AppGoRoute(
      path: RegisterRoutes.register.path,
      name: RegisterRoutes.register.name,
      builder: (BuildContext context, GoRouterState state) {
        return const RegisterScreen();
      },
    ),
  ];
}
