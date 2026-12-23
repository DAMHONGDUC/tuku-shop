import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/checkout/domain/domain.dart';

import 'checkout_controller.dart';

/// One scroll in decision order: what you buy, where it goes, how it ships,
/// how you pay, a voucher, then Place order in the thumb zone.
class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key, this.lineIds = const {}});

  final Set<String> lineIds;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CheckoutController>()..init(lineIds: lineIds),
      child: const _View(),
    );
  }
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return BlocConsumer<CheckoutController, CheckoutState>(
      listenWhen: (a, b) =>
          a.placedOrder != b.placedOrder || a.placeFailures != b.placeFailures,
      listener: (context, state) {
        final order = state.placedOrder;
        if (order != null) {
          context.go(CheckoutRoutes.orderSuccessLocation(order.id));
        } else {
          SDNotice(
            message: context.loc.checkout_place_failed,
            kind: SDNoticeKind.error,
          ).show(context);
        }
      },
      builder: (context, state) {
        return SDKeyboardDismiss(
          child: Scaffold(
            backgroundColor: colors.background,
            appBar: AppTopBar(
              title: context.loc.checkout_title,
              showCart: false,
            ),
            bottomNavigationBar: _PlaceOrderDock(state: state),
            body: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: SDDimension.gutter,
                vertical: SDSpacingConstant.h16,
              ),
              children: [
                _ItemsSection(state: state),
                SizedBox(height: SDSpacingConstant.h12),
                _AddressSection(state: state),
                SizedBox(height: SDSpacingConstant.h12),
                _ShippingSection(state: state),
                SizedBox(height: SDSpacingConstant.h12),
                _PaymentSection(state: state),
                SizedBox(height: SDSpacingConstant.h12),
                _VoucherSection(state: state),
                SizedBox(height: SDSpacingConstant.h12),
                _SummarySection(state: state),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child, this.action});

  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    return SDCard(
      padding: EdgeInsets.all(SDSpacingConstant.r16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: SDTextStyle.bodyStrong(colors)),
              ),
              ?action,
            ],
          ),
          SizedBox(height: SDSpacingConstant.h12),
          child,
        ],
      ),
    );
  }
}

/// Skeleton, error-with-retry or [loaded], by [status].
Widget _section(
  SectionStatus status, {
  required VoidCallback onRetry,
  required Widget Function() loaded,
  double skeletonHeight = 48,
}) {
  return switch (status) {
    SectionStatus.loading => SDSkeleton(height: skeletonHeight),
    SectionStatus.error => SectionError(onRetry: onRetry),
    SectionStatus.loaded => loaded(),
  };
}

class _ItemsSection extends StatelessWidget {
  const _ItemsSection({required this.state});

  final CheckoutState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final controller = context.read<CheckoutController>();

    return _Card(
      title: state.linesStatus == SectionStatus.loaded
          ? context.loc.checkout_items(state.lines.length)
          : context.loc.checkout_items_title,
      child: _section(
        state.linesStatus,
        onRetry: controller.loadLines,
        skeletonHeight: 80,
        loaded: () {
          return Column(
            children: [
              for (final line in state.lines)
                Padding(
                  padding: EdgeInsets.only(bottom: SDSpacingConstant.h8),
                  child: Row(
                    children: [
                      CatalogImage(
                        path: line.imageUrl,
                        width: 48,
                        height: 60,
                        borderRadius: SDSpacingConstant.r8,
                      ),
                      SizedBox(width: SDSpacingConstant.w12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              line.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SDTextStyle.body(colors),
                            ),
                            Text(
                              '${line.colorName} · ${line.size} · ×${line.quantity}',
                              style: SDTextStyle.caption(colors),
                            ),
                          ],
                        ),
                      ),
                      PriceText(price: line.total),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _AddressSection extends StatelessWidget {
  const _AddressSection({required this.state});

  final CheckoutState state;

  Future<void> _change(BuildContext context) async {
    final controller = context.read<CheckoutController>();
    final id = await context.push<String>(
      AddressRoutes.pickLocation(selectedId: state.address?.id),
    );
    // Reload either way: the user may have added or edited addresses.
    await controller.loadAddress(selectId: id);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final address = state.address;

    return _Card(
      title: context.loc.checkout_ship_to,
      action: state.addressStatus == SectionStatus.loaded
          ? GestureDetector(
              onTap: () => _change(context),
              child: Text(
                address == null
                    ? context.loc.address_add
                    : context.loc.checkout_change,
                style: SDTextStyle.bodyStrong(colors)
                    .copyWith(color: colors.primary),
              ),
            )
          : null,
      child: _section(
        state.addressStatus,
        onRetry: context.read<CheckoutController>().loadAddress,
        loaded: () {
          return address == null
              ? Text(
                  context.loc.checkout_no_address,
                  style: SDTextStyle.body(colors)
                      .copyWith(color: colors.danger),
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.location_on_outlined, color: colors.primary),
                    SizedBox(width: SDSpacingConstant.w8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${address.fullName} · ${address.phone}',
                            style: SDTextStyle.bodyStrong(colors),
                          ),
                          SizedBox(height: SDSpacingConstant.h2),
                          Text(
                            address.singleLine,
                            style: SDTextStyle.body(colors)
                                .copyWith(color: colors.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
        },
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.selected,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.icon,
  });

  final bool selected;
  final String title;
  final String? subtitle;
  final String? trailing;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SDSpacingConstant.r12),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: SDSpacingConstant.h8),
          child: Row(
            children: [
              AnimatedContainer(
                duration: UIConstants.navFast,
                width: SDSpacingConstant.w20,
                height: SDSpacingConstant.h20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? colors.primary : colors.line,
                    width: selected ? 6 : 2,
                  ),
                ),
              ),
              SizedBox(width: SDSpacingConstant.w12),
              if (icon != null) ...[
                Icon(icon, size: SDSpacingConstant.r20, color: colors.muted),
                SizedBox(width: SDSpacingConstant.w8),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: SDTextStyle.body(colors)),
                    if (subtitle != null)
                      Text(subtitle!, style: SDTextStyle.caption(colors)),
                  ],
                ),
              ),
              if (trailing != null)
                Text(trailing!, style: SDTextStyle.bodyStrong(colors)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShippingSection extends StatelessWidget {
  const _ShippingSection({required this.state});

  final CheckoutState state;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<CheckoutController>();
    final subtotal = state.subtotal;

    return _Card(
      title: context.loc.checkout_shipping,
      child: _section(
        state.shippingStatus,
        onRetry: controller.loadShipping,
        skeletonHeight: 88,
        loaded: () {
          return Column(
            children: [
              for (final m in state.shippingMethods)
                _OptionTile(
                  selected: m.id == state.shippingId,
                  title: m.name,
                  subtitle: context.loc.checkout_shipping_days(
                    m.minDays,
                    m.maxDays,
                  ),
                  trailing:
                      m.feeFor(subtotal) == 0 ||
                          (m.id == 'standard' &&
                              state.voucher?.freeShipping == true)
                      ? context.loc.checkout_free
                      : AppFormat.price(m.feeFor(subtotal)),
                  onTap: () => controller.selectShipping(m.id),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _PaymentSection extends StatelessWidget {
  const _PaymentSection({required this.state});

  final CheckoutState state;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<CheckoutController>();

    return _Card(
      title: context.loc.checkout_payment,
      child: _section(
        state.paymentStatus,
        onRetry: controller.loadPayment,
        skeletonHeight: 120,
        loaded: () {
          return Column(
            children: [
              for (final m in state.paymentMethods)
                _OptionTile(
                  selected: m.id == state.paymentId,
                  title: m.name,
                  icon: switch (m.type) {
                    PaymentType.cashOnDelivery => Icons.payments_outlined,
                    PaymentType.card => Icons.credit_card,
                    PaymentType.wallet => Icons.account_balance_wallet_outlined,
                  },
                  onTap: () => controller.selectPayment(m.id),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _VoucherSection extends StatefulWidget {
  const _VoucherSection({required this.state});

  final CheckoutState state;

  @override
  State<_VoucherSection> createState() => _VoucherSectionState();
}

class _VoucherSectionState extends State<_VoucherSection> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final controller = context.read<CheckoutController>();
    final state = widget.state;
    final voucher = state.voucher;

    return _Card(
      title: context.loc.checkout_voucher,
      child: voucher != null
          ? Row(
              children: [
                Icon(Icons.local_offer, color: colors.success),
                SizedBox(width: SDSpacingConstant.w8),
                Expanded(
                  child: Text(
                    voucher.freeShipping
                        ? context.loc.checkout_voucher_free_shipping(
                            voucher.code,
                          )
                        : context.loc.checkout_voucher_percent(
                            voucher.code,
                            voucher.percentOff,
                          ),
                    style: SDTextStyle.body(colors),
                  ),
                ),
                SDButton(
                  label: context.loc.cart_remove,
                  size: SDButtonSize.small,
                  variant: SDButtonVariant.secondary,
                  onPressed: () {
                    _code.clear();
                    controller.removeVoucher();
                  },
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SDTextField(
                        controller: _code,
                        hint: context.loc.checkout_voucher_hint,
                        inputFormatters: <TextInputFormatter>[_UpperCase()],
                        textInputAction: TextInputAction.done,
                        errorText: state.voucherStatus == VoucherStatus.invalid
                            ? context.loc.checkout_voucher_invalid
                            : null,
                        onChanged: (_) => controller.clearVoucherError(),
                        onSubmitted: controller.applyVoucher,
                      ),
                    ),
                    SizedBox(width: SDSpacingConstant.w8),
                    SDButton(
                      label: context.loc.checkout_apply,
                      onPressed: () => controller.applyVoucher(_code.text),
                      variant: SDButtonVariant.secondary,
                      size: SDButtonSize.small,
                      busy: state.voucherStatus == VoucherStatus.applying,
                    ),
                  ],
                ),
                SizedBox(height: SDSpacingConstant.h8),
                Text(
                  context.loc.checkout_voucher_try,
                  style: SDTextStyle.caption(colors),
                ),
              ],
            ),
    );
  }
}

class _SummarySection extends StatelessWidget {
  const _SummarySection({required this.state});

  final CheckoutState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final t = state.totals;

    Widget row(String label, String value, {Color? color, bool bold = false}) {
      final style = bold
          ? SDTextStyle.bodyStrong(colors)
          : SDTextStyle.body(colors);
      return Padding(
        padding: EdgeInsets.only(bottom: SDSpacingConstant.h8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: style.copyWith(color: bold ? colors.ink : colors.muted),
            ),
            Text(
              value,
              style: style.copyWith(
                color: color ?? colors.ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      );
    }

    return _Card(
      title: context.loc.checkout_summary,
      child: Column(
        children: [
          row(context.loc.cart_subtotal, AppFormat.price(t.subtotal)),
          if (t.discount > 0)
            row(
              context.loc.checkout_discount,
              '−${AppFormat.price(t.discount)}',
              color: colors.success,
            ),
          row(
            context.loc.cart_shipping,
            t.shippingFee == 0
                ? context.loc.checkout_free
                : AppFormat.price(t.shippingFee),
            color: t.shippingFee == 0 ? colors.success : null,
          ),
          const SDDivider(),
          SizedBox(height: SDSpacingConstant.h12),
          row(context.loc.cart_total, AppFormat.price(t.total), bold: true),
        ],
      ),
    );
  }
}

class _PlaceOrderDock extends StatelessWidget {
  const _PlaceOrderDock({required this.state});

  final CheckoutState state;

  @override
  Widget build(BuildContext context) {
    return SDBottomActions(
      actions: <Widget>[
        SDButton(
          label: context.loc.checkout_place_order(
            AppFormat.price(state.totals.total),
          ),
          onPressed: state.canPlace
              ? () => context.read<CheckoutController>().placeOrder()
              : null,
          busy: state.isPlacing,
        ),
      ],
    );
  }
}

/// Voucher codes are capitals, whatever the keyboard sends.
class _UpperCase extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}
