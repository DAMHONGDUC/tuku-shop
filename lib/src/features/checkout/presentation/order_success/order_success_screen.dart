import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/order/domain/domain.dart';

import 'order_success_controller.dart';

/// The peak of the flow: a check that pops in, then the order and two clear
/// next steps.
class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<OrderSuccessController>()..load(orderId),
      child: _View(orderId: orderId),
    );
  }
}

class _View extends StatelessWidget {
  const _View({required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(HomeRoutes.home.fullPath);
      },
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              SDSpacingConstant.w24,
              SDSpacingConstant.h24,
              SDSpacingConstant.w24,
              (MediaQuery.viewPaddingOf(context).bottom +
                  SDDimension.bottomEdge),
            ),
            child: Column(
              children: [
                const Spacer(),
                const _CheckBurst(),
                SizedBox(height: SDSpacingConstant.h24),
                Text(
                  context.loc.success_title,
                  style: SDTextStyle.title(colors),
                ),
                SizedBox(height: SDSpacingConstant.h8),
                Text(
                  context.loc.success_message,
                  textAlign: TextAlign.center,
                  style: SDTextStyle.body(colors).copyWith(color: colors.muted),
                ),
                SizedBox(height: SDSpacingConstant.h24),
                BlocBuilder<OrderSuccessController, OrderEntity?>(
                  builder: (context, order) {
                    return AnimatedSwitcher(
                      duration: UIConstants.navNormal,
                      child: order == null
                          ? SDSkeleton(
                              height: 120,
                              radius: UIConstants.cardRadius,
                            )
                          : _SummaryCard(order: order),
                    );
                  },
                ),
                const Spacer(),
                SDButton(
                  label: context.loc.success_track,
                  onPressed: () =>
                      context.go(MyOrderRoutes.detailLocation(orderId)),
                ),
                SizedBox(height: SDSpacingConstant.h12),
                SDButton(
                  label: context.loc.success_continue,
                  onPressed: () => context.go(HomeRoutes.home.fullPath),
                  variant: SDButtonVariant.secondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.order});

  final OrderEntity order;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final locale = Localizations.localeOf(context).toLanguageTag();

    Widget row(String label, String value) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: SDSpacingConstant.h4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: SDTextStyle.body(colors).copyWith(color: colors.muted),
            ),
            Text(value, style: SDTextStyle.amount(colors)),
          ],
        ),
      );
    }

    return SDCard(
      padding: EdgeInsets.all(SDSpacingConstant.r16),
      child: Column(
        children: [
          row(context.loc.success_order, '#${order.id}'),
          row(
            context.loc.success_arrives,
            DateFormat.MMMEd(locale).format(order.estimatedDelivery),
          ),
          row(context.loc.cart_total, AppFormat.price(order.total)),
        ],
      ),
    );
  }
}

/// A check that scales in with an overshoot, inside two soft rings.
class _CheckBurst extends StatelessWidget {
  const _CheckBurst();

  @override
  Widget build(BuildContext context) {
    final success = context.palette.success;
    final animate = !MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: animate ? 0 : 1, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.elasticOut,
      builder: (context, t, child) {
        return Transform.scale(scale: t, child: child);
      },
      child: Container(
        width: 112,
        height: 112,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: success.withValues(alpha: 0.06),
        ),
        alignment: Alignment.center,
        child: Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: success.withValues(alpha: 0.14),
          ),
          child: Icon(Icons.check_rounded, size: 48, color: success),
        ),
      ),
    );
  }
}
