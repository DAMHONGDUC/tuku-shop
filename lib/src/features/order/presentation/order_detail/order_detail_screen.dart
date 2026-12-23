import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/order/domain/domain.dart';
import 'package:tuku_shop/src/features/order/presentation/widgets/order_status_text.dart';

import 'order_detail_controller.dart';

/// One order: status headline, timeline, items, delivery and payment.
class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<OrderDetailController>()..load(orderId),
      child: _View(orderId: orderId),
    );
  }
}

class _View extends StatelessWidget {
  const _View({required this.orderId});

  final String orderId;

  Future<void> _confirmCancel(BuildContext context) async {
    final controller = context.read<OrderDetailController>();
    final ok = await SDConfirmDialog(
      title: context.loc.order_cancel_title,
      body: context.loc.order_cancel_message,
      confirmLabel: context.loc.order_cancel_confirm,
      cancelLabel: context.loc.order_cancel_keep,
    ).show(context);
    if (ok) controller.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return BlocConsumer<OrderDetailController, OrderDetailState>(
      listenWhen: (a, b) => a.action != b.action,
      listener: (context, state) {
        switch (state.action) {
          case OrderAction.cancelled:
            SDNotice(message: context.loc.order_cancelled_toast).show(context);
          case OrderAction.reordered:
            context.push(CartRoutes.cart.fullPath);
          case OrderAction.cancelFailed || OrderAction.reorderFailed:
            SDNotice(
              message: context.loc.common_load_failed,
              kind: SDNoticeKind.error,
            ).show(context);
          default:
            break;
        }
      },
      builder: (context, state) {
        final order = state.order;
        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppTopBar(
            title: order == null ? context.loc.orders_title : '#${order.id}',
            actions: [
              SDRoundButton(
                icon: Icons.support_agent_rounded,
                label: context.loc.support_title,
                onTap: () => context.push(ChatRoutes.supportLocation()),
              ),
            ],
          ),
          bottomNavigationBar: order == null
              ? null
              : _Dock(
                  order: order,
                  action: state.action,
                  onCancel: () => _confirmCancel(context),
                ),
          body: switch (state.status) {
            OrderDetailStatus.loading => ListView(
              padding: EdgeInsets.symmetric(
                horizontal: SDDimension.gutter,
                vertical: SDSpacingConstant.h16,
              ),
              children: [
                SDSkeleton(height: 72, radius: UIConstants.cardRadius),
                SizedBox(height: SDSpacingConstant.h12),
                SDSkeleton(height: 180, radius: UIConstants.cardRadius),
                SizedBox(height: SDSpacingConstant.h12),
                SDSkeleton(height: 120, radius: UIConstants.cardRadius),
              ],
            ),
            OrderDetailStatus.error => Padding(
              padding: EdgeInsets.all(SDSpacingConstant.r16),
              child: SectionError(
                onRetry: () =>
                    context.read<OrderDetailController>().load(orderId),
              ),
            ),
            OrderDetailStatus.loaded => _Body(order: order!),
          },
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.order});

  final OrderEntity order;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final label = SDTextStyle.caption(colors);
    final value = SDTextStyle.body(colors);
    final showEta =
        order.status != OrderStatus.cancelled &&
        order.status != OrderStatus.rolledBack &&
        order.status != OrderStatus.delivered;

    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: SDDimension.gutter,
        vertical: SDSpacingConstant.h16,
      ),
      children: [
        Container(
          padding: EdgeInsets.all(SDSpacingConstant.r16),
          decoration: BoxDecoration(
            color: order.status.tone(context).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(UIConstants.cardRadius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order.status.headline(context),
                style: SDTextStyle.bodyStrong(colors),
              ),
              if (showEta) ...[
                SizedBox(height: SDSpacingConstant.h4),
                Text(
                  context.loc.order_eta(
                    DateFormat.MMMEd(locale).format(order.estimatedDelivery),
                  ),
                  style: label,
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: SDSpacingConstant.h12),
        SDCard(
          padding: EdgeInsets.all(SDSpacingConstant.r16),
          child: _Timeline(order: order),
        ),
        SizedBox(height: SDSpacingConstant.h12),
        SDCard(
          padding: EdgeInsets.all(SDSpacingConstant.r16),
          child: Column(
            children: [
              for (final item in order.items)
                Padding(
                  padding: EdgeInsets.only(bottom: SDSpacingConstant.h12),
                  child: InkWell(
                    onTap: () => context.push(
                      ProductRoutes.productDetailLocation(item.productId),
                    ),
                    child: Row(
                      children: [
                        CatalogImage(
                          path: item.imageUrl,
                          width: 56,
                          height: 70,
                          borderRadius: SDSpacingConstant.r8,
                        ),
                        SizedBox(width: SDSpacingConstant.w12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name, style: value),
                              Text(
                                '${item.colorName} · ${item.size} · ×${item.quantity}',
                                style: label,
                              ),
                            ],
                          ),
                        ),
                        PriceText(price: item.total),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: SDSpacingConstant.h12),
        SDCard(
          padding: EdgeInsets.all(SDSpacingConstant.r16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.loc.checkout_ship_to, style: label),
              SizedBox(height: SDSpacingConstant.h4),
              Text(
                '${order.shipTo.fullName} · ${order.shipTo.phone}',
                style: value,
              ),
              Text(order.shipTo.address, style: label),
              SizedBox(height: SDSpacingConstant.h12),
              Text(context.loc.checkout_payment, style: label),
              SizedBox(height: SDSpacingConstant.h4),
              Text(
                '${order.paymentMethod} · ${order.shippingMethod}',
                style: value,
              ),
              SizedBox(height: SDSpacingConstant.h12),
              const SDDivider(),
              SizedBox(height: SDSpacingConstant.h12),
              _row(
                context,
                context.loc.cart_subtotal,
                AppFormat.price(order.subtotal),
              ),
              if (order.discount > 0)
                _row(
                  context,
                  order.voucherCode == null
                      ? context.loc.checkout_discount
                      : '${context.loc.checkout_discount} (${order.voucherCode})',
                  '−${AppFormat.price(order.discount)}',
                ),
              _row(
                context,
                context.loc.cart_shipping,
                order.shippingFee == 0
                    ? context.loc.checkout_free
                    : AppFormat.price(order.shippingFee),
              ),
              _row(
                context,
                context.loc.cart_total,
                AppFormat.price(order.total),
                bold: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, String l, String v, {bool bold = false}) {
    final colors = context.palette;
    final style = bold
        ? SDTextStyle.bodyStrong(colors)
        : SDTextStyle.body(colors);
    return Padding(
      padding: EdgeInsets.only(bottom: SDSpacingConstant.h4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            l,
            style: style.copyWith(color: bold ? colors.ink : colors.muted),
          ),
          Text(
            v,
            style: style.copyWith(
              color: colors.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// The steps an order goes through; done steps carry their time.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.order});

  final OrderEntity order;

  static const _happyPath = [
    OrderStatus.waitingForConfirmation,
    OrderStatus.waitingForPickup,
    OrderStatus.waitingForDelivery,
    OrderStatus.delivered,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final reached = {for (final e in order.events) e.status: e.at};
    // A cancelled or returned order ends where it stopped.
    final steps =
        order.status == OrderStatus.cancelled ||
            order.status == OrderStatus.rolledBack
        ? order.events.map((e) => e.status).toList()
        : _happyPath;

    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: SDSpacingConstant.w20,
                  child: Column(
                    children: [
                      Container(
                        width: SDSpacingConstant.w14,
                        height: SDSpacingConstant.h14,
                        margin: EdgeInsets.only(top: SDSpacingConstant.h2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: steps[i] == order.status
                              ? steps[i].tone(context)
                              : reached.containsKey(steps[i])
                              ? colors.success
                              : colors.line,
                          boxShadow: steps[i] == order.status
                              ? [
                                  BoxShadow(
                                    color: steps[i]
                                        .tone(context)
                                        .withValues(alpha: 0.2),
                                    spreadRadius: 4,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: reached.containsKey(steps[i + 1])
                                ? colors.success
                                : colors.line,
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(width: SDSpacingConstant.w12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: SDSpacingConstant.h16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[i].label(context),
                          style:
                              (reached.containsKey(steps[i])
                                      ? SDTextStyle.bodyStrong(colors)
                                      : SDTextStyle.body(colors))
                                  .copyWith(
                                    color: reached.containsKey(steps[i])
                                        ? colors.ink
                                        : colors.muted,
                                  ),
                        ),
                        if (reached[steps[i]] case final at?)
                          Text(
                            DateFormat.MMMd(locale).add_Hm().format(at),
                            style: SDTextStyle.caption(colors),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Dock extends StatelessWidget {
  const _Dock({
    required this.order,
    required this.action,
    required this.onCancel,
  });

  final OrderEntity order;
  final OrderAction action;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<OrderDetailController>();

    return SDBottomActions(
      actions: <Widget>[
        if (order.canCancel)
          SDButton(
            label: context.loc.order_cancel,
            onPressed: onCancel,
            variant: SDButtonVariant.secondary,
            busy: action == OrderAction.cancelling,
          ),
        SDButton(
          label: context.loc.order_buy_again,
          onPressed: controller.buyAgain,
          icon: Icons.refresh_rounded,
          busy: action == OrderAction.reordering,
        ),
      ],
    );
  }
}
