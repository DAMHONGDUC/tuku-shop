import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/address/domain/domain.dart';

import 'address_form_controller.dart';

/// Add or edit an address; pops `true` once saved.
class AddressFormScreen extends StatelessWidget {
  const AddressFormScreen({super.key, this.address});

  final AddressEntity? address;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AddressFormController>(),
      child: _Form(address: address),
    );
  }
}

class _Form extends StatefulWidget {
  const _Form({this.address});

  final AddressEntity? address;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final _name = TextEditingController(text: widget.address?.fullName);
  late final _phone = TextEditingController(text: widget.address?.phone);
  late final _street = TextEditingController(text: widget.address?.street);
  late final _city = TextEditingController(text: widget.address?.city);
  late final _state = TextEditingController(text: widget.address?.state);
  late final _postal = TextEditingController(text: widget.address?.postalCode);
  late String _label = widget.address?.label ?? 'Home';
  late bool _isDefault = widget.address?.isDefault ?? false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _street, _city, _state, _postal]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    context.read<AddressFormController>().save(
      AddressEntity(
        id: widget.address?.id ?? '',
        label: _label,
        fullName: _name.text.trim(),
        phone: _phone.text.trim(),
        street: _street.text.trim(),
        city: _city.text.trim(),
        state: _state.text.trim(),
        postalCode: _postal.text.trim(),
        isDefault: _isDefault,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final loc = context.loc;

    return BlocConsumer<AddressFormController, AddressFormState>(
      listener: (context, state) {
        if (state.saved != null) context.pop(true);
        if (state.saveFailed) {
          SDNotice(
            message: loc.address_save_failed,
            kind: SDNoticeKind.error,
          ).show(context);
        }
      },
      builder: (context, state) {
        String? error(AddressField f) =>
            state.errors.contains(f) ? loc.address_field_invalid : null;

        Widget field(
          String label,
          TextEditingController controller,
          AddressField f, {
          TextInputType? keyboard,
        }) {
          return Padding(
            padding: EdgeInsets.only(bottom: SDSpacingConstant.h12),
            child: SDTextField(
              label: label,
              controller: controller,
              keyboardType: keyboard,
              textInputAction: TextInputAction.next,
              errorText: error(f),
            ),
          );
        }

        return SDKeyboardDismiss(
          child: Scaffold(
            backgroundColor: colors.background,
            appBar: AppTopBar(
              title: widget.address == null
                  ? loc.address_add
                  : loc.address_edit,
              showCart: false,
            ),
            body: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: SDDimension.gutter,
                vertical: SDSpacingConstant.h16,
              ),
              children: [
                Wrap(
                  spacing: SDSpacingConstant.w8,
                  children: [
                    for (final label in ['Home', 'Office', 'Other'])
                      SDChoiceChip(
                        label: label,
                        selected: _label == label,
                        onTap: () => setState(() => _label = label),
                      ),
                  ],
                ),
                SizedBox(height: SDSpacingConstant.h16),
                field(loc.address_full_name, _name, AddressField.fullName),
                field(
                  loc.address_phone,
                  _phone,
                  AddressField.phone,
                  keyboard: TextInputType.phone,
                ),
                field(loc.address_street, _street, AddressField.street),
                field(loc.address_city, _city, AddressField.city),
                Row(
                  children: [
                    Expanded(
                      child: field(
                        loc.address_state,
                        _state,
                        AddressField.state,
                      ),
                    ),
                    SizedBox(width: SDSpacingConstant.w12),
                    Expanded(
                      child: field(
                        loc.address_postal_code,
                        _postal,
                        AddressField.postalCode,
                      ),
                    ),
                  ],
                ),
                SDCard(
                  child: SDRow(
                    label: loc.address_make_default,
                    emphasized: true,
                    trailing: SDSwitch(
                      value: _isDefault,
                      semanticLabel: loc.address_make_default,
                      onChanged: (bool on) => setState(() => _isDefault = on),
                    ),
                  ),
                ),
                SizedBox(height: SDSpacingConstant.h16),
                SDButton(
                  label: loc.address_save,
                  onPressed: _save,
                  busy: state.isSaving,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
