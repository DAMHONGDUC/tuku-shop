import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/auth/domain/domain.dart';

import 'components/demo_account_card.dart';
import 'login_controller.dart';

final _kLogoSize = SDSpacingConstant.r64;

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LoginController>(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  // Pre-filled so a reviewer can sign straight back in after a logout.
  final _emailController = TextEditingController(text: DemoAccount.email);
  final _passwordController = TextEditingController(text: DemoAccount.password);
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<LoginController>().login(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  void _fillDemoAccount() {
    _emailController.text = DemoAccount.email;
    _passwordController.text = DemoAccount.password;
  }

  String? _fieldErrorText(LoginFieldError? error) => switch (error) {
    LoginFieldError.emailEmpty => context.loc.login_error_email_empty,
    LoginFieldError.emailInvalid => context.loc.login_error_email_invalid,
    LoginFieldError.passwordEmpty => context.loc.login_error_password_empty,
    null => null,
  };

  String _failureText(LoginFailureReason reason) => switch (reason) {
    LoginFailureReason.invalidCredentials =>
      context.loc.login_error_invalid_credentials,
    LoginFailureReason.unknown => context.loc.login_error_unknown,
  };

  void _onStateChanged(BuildContext context, LoginState state) {
    if (state is LoginSuccessState) {
      context.go(HomeRoutes.home.fullPath);
    } else if (state is LoginFailureState) {
      SDNotice(
        message: _failureText(state.reason),
        kind: SDNoticeKind.error,
      ).show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return BlocConsumer<LoginController, LoginState>(
      listener: _onStateChanged,
      builder: (context, state) {
        final isLoading = state is LoginLoadingState;
        final validation = state is LoginValidationErrorState ? state : null;

        return SDKeyboardDismiss(
          child: Scaffold(
            backgroundColor: colors.background,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: SDSpacingConstant.w24,
                  vertical: SDSpacingConstant.h40,
                ),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _LoginHeader(),
                      SizedBox(height: SDSpacingConstant.h32),
                      DemoAccountCard(onUse: _fillDemoAccount),
                      SizedBox(height: SDSpacingConstant.h24),
                      SDTextField(
                        controller: _emailController,
                        label: context.loc.login_email_label,
                        hint: context.loc.login_email_hint,
                        prefixIcon: Icons.mail_outline,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        errorText: _fieldErrorText(validation?.emailError),
                      ),
                      SizedBox(height: SDSpacingConstant.h16),
                      SDTextField(
                        controller: _passwordController,
                        label: context.loc.login_password_label,
                        hint: context.loc.login_password_hint,
                        prefixIcon: Icons.lock_outline,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        errorText: _fieldErrorText(validation?.passwordError),
                        onSubmitted: (_) => _submit(),
                        suffix: IconButton(
                          tooltip: context.loc.login_password_label,
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: SDIcon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: colors.muted,
                          ),
                        ),
                      ),
                      SizedBox(height: SDSpacingConstant.h32),
                      SDButton(
                        label: context.loc.login_button,
                        onPressed: _submit,
                        busy: isLoading,
                      ),
                      SizedBox(height: SDSpacingConstant.h24),
                      _RegisterPrompt(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return Column(
      children: [
        Container(
          width: _kLogoSize,
          height: _kLogoSize,
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(SDSpacingConstant.r16),
          ),
          child: Center(
            child: SDIcon(
              Icons.shopping_bag_outlined,
              size: SDIconSize.large,
              color: colors.onPrimary,
            ),
          ),
        ),
        SizedBox(height: SDSpacingConstant.h16),
        Text(context.loc.app_name, style: SDTextStyle.title(colors)),
        SizedBox(height: SDSpacingConstant.h24),
        Text(context.loc.login_title, style: SDTextStyle.title(colors)),
        SizedBox(height: SDSpacingConstant.h8),
        Text(
          context.loc.login_subtitle,
          textAlign: TextAlign.center,
          style: SDTextStyle.body(colors).copyWith(color: colors.muted),
        ),
      ],
    );
  }
}

class _RegisterPrompt extends StatelessWidget {
  const _RegisterPrompt();

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: SDSpacingConstant.w12,
      children: [
        Text(
          context.loc.login_no_account,
          style: SDTextStyle.body(colors).copyWith(color: colors.muted),
        ),
        SDButton(
          label: context.loc.login_register,
          size: SDButtonSize.small,
          variant: SDButtonVariant.secondary,
          onPressed: () => context.push(RegisterRoutes.register.fullPath),
        ),
      ],
    );
  }
}
