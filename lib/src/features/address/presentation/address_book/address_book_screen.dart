import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/address/domain/domain.dart';

import 'address_book_controller.dart';

/// Saved addresses. In pick mode a tap returns that address's id.
class AddressBookScreen extends StatelessWidget {
  const AddressBookScreen({super.key, this.pickMode = false, this.selectedId});

  final bool pickMode;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AddressBookController>()..load(),
      child: _View(pickMode: pickMode, selectedId: selectedId),
    );
  }
}

class _View extends StatelessWidget {
  const _View({required this.pickMode, this.selectedId});

  final bool pickMode;
  final String? selectedId;

  Future<void> _openForm(BuildContext context, [AddressEntity? address]) async {
    final saved = await context.push<bool>(
      AddressRoutes.addressForm.fullPath,
      extra: address,
    );
    if (saved == true && context.mounted) {
      context.read<AddressBookController>().load(silent: true);
    }
  }

  void _openActions(BuildContext context, AddressEntity address) {
    final AddressBookController controller = context
        .read<AddressBookController>();
    void choose(VoidCallback action) {
      Navigator.of(context, rootNavigator: true).pop();
      action();
    }

    SDSheet(
      title: address.label,
      closeLabel: MaterialLocalizations.of(context).closeButtonTooltip,
      child: SDCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (!address.isDefault) ...<Widget>[
              SDRow(
                label: context.loc.address_set_default,
                emphasized: true,
                leading: const SDIcon(SDGlyph.check),
                onTap: () => choose(() => controller.setDefault(address.id)),
              ),
              const SDDivider(),
            ],
            SDRow(
              label: context.loc.address_delete,
              emphasized: true,
              leading: SDIcon(
                Icons.delete_outline_rounded,
                color: context.palette.danger,
              ),
              onTap: () => choose(() => controller.delete(address.id)),
            ),
          ],
        ),
      ),
    ).show<void>(context);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final empty = context.select<AddressBookController, bool>(
      (c) =>
          c.state.status == AddressBookStatus.loaded &&
          c.state.addresses.isEmpty,
    );

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppTopBar(
        title: pickMode
            ? context.loc.address_pick_title
            : context.loc.address_book_title,
      ),
      bottomNavigationBar: SDBottomActions(
        actions: <Widget>[
          SDButton(
            label: context.loc.address_add,
            icon: SDGlyph.add,
            variant: empty
                ? SDButtonVariant.primary
                : SDButtonVariant.secondary,
            onPressed: () => _openForm(context),
          ),
        ],
      ),
      body: BlocBuilder<AddressBookController, AddressBookState>(
        builder: (context, state) {
          final controller = context.read<AddressBookController>();
          return switch (state.status) {
            AddressBookStatus.loading => ListView(
              padding: EdgeInsets.symmetric(
                horizontal: SDDimension.gutter,
                vertical: SDSpacingConstant.h16,
              ),
              children: const [ListSkeleton(lines: 3, card: true)],
            ),
            AddressBookStatus.error => Padding(
              padding: EdgeInsets.all(SDSpacingConstant.r16),
              child: SectionError(onRetry: controller.load),
            ),
            AddressBookStatus.loaded when state.addresses.isEmpty => Center(
              child: SDEmptyState(
                kind: SDEmptyKind.page,
                icon: Icons.location_on_outlined,
                title: context.loc.address_empty_title,
                body: context.loc.address_empty_message,
              ),
            ),
            AddressBookStatus.loaded => ListView.separated(
              padding: EdgeInsets.fromLTRB(
                SDDimension.gutter,
                SDSpacingConstant.h8,
                SDDimension.gutter,
                SDSpacingConstant.h16,
              ),
              itemCount: state.addresses.length,
              separatorBuilder: (_, _) {
                return SizedBox(height: SDSpacingConstant.h12);
              },
              itemBuilder: (context, index) {
                final address = state.addresses[index];
                return AddressCard(
                  address: address,
                  selected: pickMode && address.id == selectedId,
                  onTap: pickMode
                      ? () => context.pop(address.id)
                      : () => _openForm(context, address),
                  trailing: pickMode
                      ? IconButton(
                          tooltip: context.loc.address_edit,
                          icon: SDIcon(SDGlyph.edit, color: colors.muted),
                          onPressed: () => _openForm(context, address),
                        )
                      : IconButton(
                          tooltip: MaterialLocalizations.of(context)
                              .showMenuTooltip,
                          icon: SDIcon(Icons.more_vert, color: colors.muted),
                          onPressed: () => _openActions(context, address),
                        ),
                );
              },
            ),
          };
        },
      ),
    );
  }
}

/// One address: label chip, default badge, name, phone and the address.
class AddressCard extends StatelessWidget {
  const AddressCard({
    super.key,
    required this.address,
    this.onTap,
    this.selected = false,
    this.trailing,
  });

  final AddressEntity address;
  final VoidCallback? onTap;
  final bool selected;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return SDCard(
      onTap: onTap,
      outline: selected ? colors.primary : null,
      padding: EdgeInsets.all(SDSpacingConstant.r16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    TagChip(label: address.label, color: colors.muted),
                    if (address.isDefault) ...[
                      SizedBox(width: SDSpacingConstant.w8),
                      TagChip(
                        label: context.loc.address_default,
                        color: colors.primary,
                      ),
                    ],
                  ],
                ),
                SizedBox(height: SDSpacingConstant.h8),
                Text(
                  '${address.fullName} · ${address.phone}',
                  style: SDTextStyle.bodyStrong(colors),
                ),
                SizedBox(height: SDSpacingConstant.h4),
                Text(
                  address.singleLine,
                  style: SDTextStyle.body(colors).copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
