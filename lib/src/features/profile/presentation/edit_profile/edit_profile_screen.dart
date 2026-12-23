import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/auth/domain/domain.dart';

import 'edit_profile_controller.dart';

/// Name and phone; pops with the updated user.
class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<EditProfileController>()..load(),
      child: const _View(),
    );
  }
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final loc = context.loc;

    return BlocConsumer<EditProfileController, EditProfileState>(
      listener: (context, state) {
        if (state.saved != null) context.pop(state.saved);
        if (state.saveFailed) {
          SDNotice(
            message: loc.address_save_failed,
            kind: SDNoticeKind.error,
          ).show(context);
        }
      },
      builder: (context, state) {
        return SDKeyboardDismiss(
          child: Scaffold(
            backgroundColor: colors.background,
            appBar: AppTopBar(title: loc.profile_edit, showCart: false),
            body: switch (state.status) {
              EditProfileStatus.loading => ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: SDDimension.gutter,
                  vertical: SDSpacingConstant.h16,
                ),
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    SDSkeleton(
                      height: SDSpacingConstant.h56,
                      radius: SDSpacingConstant.r12,
                    ),
                    SizedBox(height: SDSpacingConstant.h12),
                  ],
                ],
              ),
              EditProfileStatus.error => Padding(
                padding: EdgeInsets.all(SDSpacingConstant.r16),
                child: SectionError(
                  onRetry: context.read<EditProfileController>().load,
                ),
              ),
              EditProfileStatus.loaded => _Form(
                key: ValueKey(state.user!.id),
                user: state.user!,
                state: state,
              ),
            },
          ),
        );
      },
    );
  }
}

class _Form extends StatefulWidget {
  const _Form({super.key, required this.user, required this.state});

  final UserEntity user;
  final EditProfileState state;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final _name = TextEditingController(text: widget.user.fullName);
  late final _phone = TextEditingController(text: widget.user.phone);
  late final _email = TextEditingController(text: widget.user.email);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;

    final state = widget.state;

    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: SDDimension.gutter,
        vertical: SDSpacingConstant.h16,
      ),
      children: [
        SDTextField(
          controller: _name,
          label: loc.address_full_name,
          errorText: state.invalidField == 'full_name'
              ? loc.address_field_invalid
              : null,
        ),
        SizedBox(height: SDSpacingConstant.h12),
        SDTextField(
          controller: _phone,
          label: loc.address_phone,
          errorText: state.invalidField == 'phone'
              ? loc.address_field_invalid
              : null,
          keyboardType: TextInputType.phone,
        ),
        SizedBox(height: SDSpacingConstant.h12),
        SDTextField(
          controller: _email,
          label: loc.login_email_label,
          enabled: false,
        ),
        SizedBox(height: SDSpacingConstant.h24),
        SDButton(
          label: loc.profile_save,
          onPressed: () {
            FocusScope.of(context).unfocus();
            context.read<EditProfileController>().save(
              fullName: _name.text,
              phone: _phone.text,
            );
          },
          busy: state.isSaving,
        ),
      ],
    );
  }
}
