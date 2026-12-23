import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/order/presentation/widgets/order_card.dart';
import 'package:tuku_shop/src/features/order/presentation/widgets/order_status_text.dart';

import 'orders_list_controller.dart';

/// My orders: one tab per status; a tab loads the first time it opens.
class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key, this.initialStatus});

  final OrderStatus? initialStatus;

  @override
  Widget build(BuildContext context) {
    final tabs = OrderStatusExt.tabs;
    final colors = context.palette;

    return DefaultTabController(
      length: tabs.length,
      initialIndex: initialStatus == null
          ? 0
          : tabs.indexOf(initialStatus!).clamp(0, tabs.length - 1),
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppTopBar(
          title: context.loc.orders_title,
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelStyle: SDTextStyle.bodyStrong(colors),
            unselectedLabelStyle: SDTextStyle.body(colors),
            tabs: [for (final s in tabs) Tab(text: s.label(context))],
          ),
        ),
        body: TabBarView(
          children: [for (final s in tabs) _OrdersTab(status: s)],
        ),
      ),
    );
  }
}

class _OrdersTab extends StatefulWidget {
  const _OrdersTab({required this.status});

  final OrderStatus status;

  @override
  State<_OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<_OrdersTab>
    with AutomaticKeepAliveClientMixin {
  late final _controller = getIt<OrdersListController>()..load(widget.status);

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocProvider.value(
      value: _controller,
      child: BlocBuilder<OrdersListController, OrdersListState>(
        builder: (context, state) {
          final padding = EdgeInsets.fromLTRB(
            SDDimension.gutter,
            SDSpacingConstant.h16,
            SDDimension.gutter,
            MediaQuery.paddingOf(context).bottom + SDSpacingConstant.h24,
          );
          return switch (state.status) {
            OrdersListStatus.loading => ListView(
              padding: padding,
              children: const [
                ListSkeleton(
                  leading: ListSkeletonLeading.thumbnail,
                  lines: 3,
                  card: true,
                ),
              ],
            ),
            OrdersListStatus.error => Padding(
              padding: padding,
              child: SectionError(
                onRetry: () => _controller.load(widget.status),
              ),
            ),
            // A tab body: its own bar sits under the centred empty state.
            OrdersListStatus.loaded when state.items.isEmpty => Column(
              children: [
                Expanded(
                  child: Center(
                    child: SDEmptyState(
                      kind: SDEmptyKind.page,
                      icon: Icons.receipt_long_outlined,
                      title: context.loc.orders_empty_title,
                      body: context.loc.orders_empty_message,
                    ),
                  ),
                ),
                SDBottomActions(
                  actions: <Widget>[
                    SDButton(
                      label: context.loc.common_start_shopping,
                      onPressed: () => context.go(HomeRoutes.home.fullPath),
                    ),
                  ],
                ),
              ],
            ),
            OrdersListStatus.loaded => LoadMoreListener(
              onLoadMore: _controller.loadMore,
              child: SDRefreshIndicator(
                onRefresh: () => _controller.load(widget.status, silent: true),
                child: ListView.separated(
                  padding: padding,
                  itemCount: state.items.length + (state.isLoadingMore ? 1 : 0),
                  separatorBuilder: (_, _) {
                    return SizedBox(height: SDSpacingConstant.h12);
                  },
                  itemBuilder: (context, index) {
                    if (index >= state.items.length) {
                      return SDSkeleton(
                        height: 150,
                        radius: UIConstants.cardRadius,
                      );
                    }
                    final order = state.items[index];
                    return OrderCard(
                      order: order,
                      onTap: () =>
                          context.push(MyOrderRoutes.detailLocation(order.id)),
                    );
                  },
                ),
              ),
            ),
          };
        },
      ),
    );
  }
}
