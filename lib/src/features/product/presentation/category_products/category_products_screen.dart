import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/product/presentation/product_list/product_grid_section.dart';
import 'package:tuku_shop/src/features/product/presentation/product_list/product_list_controller.dart';

import 'category_products_args.dart';
import 'sort_chips.dart';

/// Products of one category (or tag), sortable and paged.
class CategoryProductsScreen extends StatelessWidget {
  const CategoryProductsScreen({super.key, required this.args});

  final CategoryProductsArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProductListController>()..load(args.query),
      child: _View(title: args.title, showSaleChip: !args.onSaleOnly),
    );
  }
}

class _View extends StatelessWidget {
  const _View({required this.title, required this.showSaleChip});

  final String title;
  final bool showSaleChip;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<ProductListController>();

    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppTopBar(title: title),
      body: LoadMoreListener(
        onLoadMore: controller.loadMore,
        child: SDRefreshIndicator(
          onRefresh: controller.refresh,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: BlocBuilder<ProductListController, ProductListState>(
                  buildWhen: (a, b) =>
                      a.query != b.query || a.totalRecord != b.totalRecord,
                  builder: (context, state) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: SDSpacingConstant.h8),
                        SortChips(
                          sort: state.query.sort,
                          onSaleOnly: state.query.onSaleOnly,
                          showSaleChip: showSaleChip,
                          onSortChanged: controller.changeSort,
                          onSaleToggled: controller.toggleOnSaleOnly,
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            SDDimension.gutter,
                            SDSpacingConstant.h12,
                            SDDimension.gutter,
                            SDSpacingConstant.h12,
                          ),
                          child: Text(
                            state.status == ProductListStatus.loaded
                                ? context.loc.products_count(state.totalRecord)
                                : ' ',
                            style: SDTextStyle.caption(context.palette),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  SDDimension.gutter,
                  0,
                  SDDimension.gutter,
                  SDSpacingConstant.h32 + MediaQuery.paddingOf(context).bottom,
                ),
                sliver: const ProductGridSection.sliver(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
