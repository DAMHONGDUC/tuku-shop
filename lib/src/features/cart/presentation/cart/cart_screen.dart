import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/cart/domain/domain.dart';

import 'cart_controller.dart';

/// The cart screen, opened from the bag icon in every app bar; reads the
/// app-wide [CartController].
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return BlocConsumer<CartController, CartState>(
      listenWhen: (a, b) => b.failureCount > a.failureCount,
      listener: (context, state) => SDNotice(
        message: context.loc.cart_update_failed,
        kind: SDNoticeKind.error,
      ).show(context),
      builder: (context, state) {
        final controller = context.read<CartController>();
        final empty = state.status == CartStatus.loaded && state.lines.isEmpty;

        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppTopBar(
            title: state.itemCount > 0
                ? context.loc.cart_title_count(state.itemCount)
                : context.loc.cart_title,
            showCart: false,
          ),
          body: SafeArea(
            bottom: false,
            child: SDRefreshIndicator(
              onRefresh: controller.load,
              child: empty
                  ? EmptyScrollView(
                      empty: SDEmptyState(
                        kind: SDEmptyKind.page,
                        icon: Icons.shopping_bag_outlined,
                        title: context.loc.cart_empty_title,
                        body: context.loc.cart_empty_message,
                      ),
                    )
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                        SDDimension.gutter,
                        SDSpacingConstant.h8,
                        SDDimension.gutter,
                        SDSpacingConstant.h24,
                      ),
                      children: [
                        switch (state.status) {
                          CartStatus.loading => const _CartSkeleton(),
                          CartStatus.error => SectionError(
                            onRetry: controller.load,
                          ),
                          CartStatus.loaded => _CartBody(state: state),
                        },
                      ],
                    ),
            ),
          ),
          bottomNavigationBar: empty
              ? SDBottomActions(
                  actions: <Widget>[
                    SDButton(
                      label: context.loc.common_start_shopping,
                      onPressed: () => context.go(HomeRoutes.home.fullPath),
                    ),
                  ],
                )
              : state.status == CartStatus.loaded
              ? _CheckoutDock(summary: state.summary)
              : null,
        );
      },
    );
  }
}

class _CartBody extends StatelessWidget {
  const _CartBody({required this.state});

  final CartState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final summary = state.summary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Rows run edge to edge so a swiped row's Delete fills the corner.
        SDCard(
          child: Column(
            children: [
              for (var i = 0; i < state.lines.length; i++) ...[
                if (i > 0) const SDDivider(),
                _CartLineTile(
                  key: ValueKey(state.lines[i].id),
                  line: state.lines[i],
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: SDSpacingConstant.h12),
        SDCard(
          color: colors.accentSoft,
          padding: EdgeInsets.all(SDSpacingConstant.r16),
          child: Column(
            children: [
              Row(
                children: [
                  SDIcon(
                    summary.qualifiesForFreeShipping
                        ? Icons.check_circle_outline_rounded
                        : Icons.local_shipping_outlined,
                    color: colors.primary,
                  ),
                  SizedBox(width: SDSpacingConstant.w8),
                  Expanded(
                    child: Text(
                      summary.qualifiesForFreeShipping
                          ? context.loc.cart_free_shipping_unlocked
                          : context.loc.cart_free_shipping_nudge(
                              AppFormat.price(summary.amountToFreeShipping),
                            ),
                      style: SDTextStyle.caption(colors)
                          .copyWith(color: colors.ink),
                    ),
                  ),
                ],
              ),
              SizedBox(height: SDSpacingConstant.h8),
              ClipRRect(
                borderRadius: BorderRadius.circular(SDSpacingConstant.r3),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: summary.freeShippingProgress),
                  duration: UIConstants.navNormal,
                  builder: (context, value, _) {
                    return LinearProgressIndicator(
                      value: value,
                      minHeight: SDSpacingConstant.h4,
                      color: colors.primary,
                      backgroundColor: colors.primary.withValues(alpha: 0.18),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: SDSpacingConstant.h12),
        SDCard(
          padding: EdgeInsets.all(SDSpacingConstant.r16),
          child: Column(
            children: [
              _SummaryRow(
                label: context.loc.cart_subtotal,
                value: AppFormat.price(summary.subtotal),
              ),
              if (summary.savings > 0) ...[
                SizedBox(height: SDSpacingConstant.h8),
                _SummaryRow(
                  label: context.loc.cart_savings,
                  value: '−${AppFormat.price(summary.savings)}',
                  valueColor: colors.success,
                ),
              ],
              SizedBox(height: SDSpacingConstant.h8),
              _SummaryRow(
                label: context.loc.cart_shipping,
                value: context.loc.cart_shipping_at_checkout,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CartLineTile extends StatelessWidget {
  const _CartLineTile({super.key, required this.line});

  final CartLine line;

  Future<void> _remove(BuildContext context) async {
    final CartController controller = context.read<CartController>();
    // Taken before the await: the removed line's context is gone after, the screen's is not.
    final BuildContext screen = Scaffold.of(context).context;
    final String message = context.loc.cart_removed(line.name);
    final String undo = context.loc.common_undo;
    final CartLine? removed = await controller.remove(line.id);

    if (removed == null || !screen.mounted) return;

    SDNotice(
      message: message,
      actionLabel: undo,
      onAction: () => controller.undoRemove(removed),
    ).show(screen);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return SDSwipeRow(
      rowKey: ValueKey<String>(line.id),
      end: SDSwipeAction(
        icon: Icons.delete_outline_rounded,
        label: context.loc.common_delete,
        color: colors.danger,
        onTriggered: () => _remove(context),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: SDSpacingConstant.w16,
          vertical: SDSpacingConstant.h12,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => context.push(
                ProductRoutes.productDetailLocation(line.productId),
              ),
              child: CatalogImage(
                path: line.imageUrl,
                width: 72,
                height: 90,
                borderRadius: UIConstants.imageRadius,
              ),
            ),
            SizedBox(width: SDSpacingConstant.w12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          line.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: SDTextStyle.body(colors),
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: context.loc.cart_remove,
                        child: InkWell(
                          onTap: () => _remove(context),
                          customBorder: const CircleBorder(),
                          child: Padding(
                            padding: EdgeInsets.all(SDSpacingConstant.r4),
                            child: Icon(
                              Icons.close,
                              size: SDSpacingConstant.r18,
                              color: colors.muted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${line.colorName} · ${line.size}',
                    style: SDTextStyle.caption(colors),
                  ),
                  SizedBox(height: SDSpacingConstant.h8),
                  Row(
                    children: [
                      Expanded(
                        child: PriceText(
                          price: line.unitPrice,
                          originalPrice: line.originalPrice,
                        ),
                      ),
                      QuantityStepper(
                        value: line.quantity,
                        max: line.maxQuantity,
                        min: 0,
                        onChanged: (q) => context
                            .read<CartController>()
                            .changeQuantity(line.id, q),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: SDTextStyle.body(colors).copyWith(color: colors.muted),
        ),
        Text(
          value,
          style: SDTextStyle.body(colors).copyWith(
            color: valueColor ?? colors.ink,
            fontFeatures: SDTextStyle.tabular,
          ),
        ),
      ],
    );
  }
}

class _CheckoutDock extends StatelessWidget {
  const _CheckoutDock({required this.summary});

  final CartSummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return BottomDock(
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.loc.cart_total, style: SDTextStyle.caption(colors)),
              PriceText(
                price: summary.subtotal,
                style: SDTextStyle.title(colors),
              ),
            ],
          ),
          SizedBox(width: SDSpacingConstant.w16),
          Expanded(
            child: SDButton(
              label: context.loc.cart_checkout,
              onPressed: () => context.push(CheckoutRoutes.checkout.fullPath),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartSkeleton extends StatelessWidget {
  const _CartSkeleton();

  @override
  Widget build(BuildContext context) {
    return const ListSkeleton(
      leading: ListSkeletonLeading.thumbnail,
      lines: 3,
      divided: true,
    );
  }
}
