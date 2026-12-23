import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/auth/domain/domain.dart';

import 'register_controller.dart';

/// Create an account; it is signed in straight away.
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<RegisterController>(),
      child: const _View(),
    );
  }
}

class _View extends StatefulWidget {
  const _View();

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<RegisterController>().submit(
      RegisterParams(
        fullName: _name.text,
        email: _email.text,
        password: _password.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final loc = context.loc;

    return BlocConsumer<RegisterController, RegisterState>(
      listener: (context, state) {
        if (state.user != null) context.go(HomeRoutes.home.fullPath);
        if (state.emailTaken || state.failed) {
          SDNotice(
            message: state.emailTaken
                ? loc.register_email_taken
                : loc.login_error_unknown,
            kind: SDNoticeKind.error,
          ).show(context);
        }
      },
      builder: (context, state) {
        String? error(RegisterField f, String message) =>
            state.errors.contains(f) ? message : null;

        return SDKeyboardDismiss(
          child: Scaffold(
            backgroundColor: colors.background,
            appBar: AppTopBar(showCart: false),
            body: SafeArea(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  SDDimension.gutter,
                  SDSpacingConstant.h8,
                  SDDimension.gutter,
                  SDSpacingConstant.h24,
                ),
                children: [
                  Text(loc.register_title, style: SDTextStyle.title(colors)),
                  SizedBox(height: SDSpacingConstant.h8),
                  Text(
                    loc.register_subtitle,
                    style: SDTextStyle.body(colors)
                        .copyWith(color: colors.muted),
                  ),
                  SizedBox(height: SDSpacingConstant.h32),
                  SDTextField(
                    controller: _name,
                    label: loc.address_full_name,
                    hint: 'Linh Nguyen',
                    prefixIcon: Icons.person_outline,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    errorText: error(
                      RegisterField.fullName,
                      loc.address_field_invalid,
                    ),
                  ),
                  SizedBox(height: SDSpacingConstant.h16),
                  SDTextField(
                    controller: _email,
                    label: loc.login_email_label,
                    hint: loc.login_email_hint,
                    prefixIcon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    errorText: error(
                      RegisterField.email,
                      loc.login_error_email_invalid,
                    ),
                  ),
                  SizedBox(height: SDSpacingConstant.h16),
                  SDTextField(
                    controller: _password,
                    label: loc.login_password_label,
                    hint: loc.register_password_hint,
                    prefixIcon: Icons.lock_outline,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    onSubmitted: (_) => _submit(),
                    errorText: error(
                      RegisterField.password,
                      loc.register_password_short,
                    ),
                    suffix: IconButton(
                      tooltip: loc.login_password_label,
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: colors.muted,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  SizedBox(height: SDSpacingConstant.h32),
                  SDButton(
                    label: loc.register_button,
                    onPressed: _submit,
                    busy: state.isSubmitting,
                  ),
                  SizedBox(height: SDSpacingConstant.h16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: SDSpacingConstant.w12,
                    children: [
                      Text(
                        loc.register_have_account,
                        style: SDTextStyle.body(colors)
                            .copyWith(color: colors.muted),
                      ),
                      SDButton(
                        label: loc.login_button,
                        size: SDButtonSize.small,
                        variant: SDButtonVariant.secondary,
                        onPressed: () => context.pop(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
