import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/product/domain/domain.dart';
import 'package:tuku_shop/src/features/product/presentation/product_detail/add_to_cart/add_to_cart_controller.dart';
import 'package:tuku_shop/src/features/product/presentation/product_detail/add_to_cart/add_to_cart_feedback.dart';
import 'package:tuku_shop/src/features/product/presentation/product_detail/components/product_action_dock.dart';
import 'package:tuku_shop/src/features/product/presentation/product_detail/product_detail_controller.dart';
import 'package:tuku_shop/src/features/product/presentation/product_detail/reviews_section/product_reviews_controller.dart';
import 'package:tuku_shop/src/features/product/presentation/product_detail/reviews_section/review_filter_chips.dart';
import 'package:tuku_shop/src/features/product/presentation/product_detail/reviews_section/reviews_section.dart';
import 'package:tuku_shop/src/features/product/presentation/product_detail/variant_section/variant_selection_controller.dart';
import 'package:tuku_shop/src/features/product/presentation/widgets/review_comment_item.dart';

/// Every review of one product, paged as you scroll, under the product
/// page's bar (back, name, cart) and its bottom actions.
class ProductReviewsScreen extends StatelessWidget {
  const ProductReviewsScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              getIt<ProductDetailController>()
                ..getProductDetail(productId: productId),
        ),
        BlocProvider(create: (_) => getIt<VariantSelectionController>()),
        BlocProvider(create: (_) => getIt<AddToCartController>()),
        BlocProvider(
          create: (_) => getIt<ProductReviewsController>()..load(productId),
        ),
      ],
      child: _View(productId: productId),
    );
  }
}

class _View extends StatelessWidget {
  const _View({required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return AddToCartFeedback(
      child: BlocConsumer<ProductDetailController, ProductDetailState>(
        listener: (context, state) {
          if (state is ProductDetailLoadedState) {
            context.read<VariantSelectionController>().init(state.product);
          }
        },
        builder: (context, state) {
          final product = state is ProductDetailLoadedState
              ? state.product
              : null;
          final reviews = context.read<ProductReviewsController>();

          return Scaffold(
            backgroundColor: colors.background,
            appBar: AppTopBar(title: product?.name ?? context.loc.pdp_reviews),
            bottomNavigationBar: product == null
                ? null
                : ProductActionDock(product: product),
            body: LoadMoreListener(
              onLoadMore: reviews.loadMore,
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      SDDimension.gutter,
                      SDSpacingConstant.h8,
                      SDDimension.gutter,
                      SDSpacingConstant.h16,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (product == null)
                            SDSkeleton(height: SDSpacingConstant.h64)
                          else
                            _Summary(product: product),
                          if (product != null) ...[
                            SizedBox(height: SDSpacingConstant.h12),
                            ReviewFilterChips(product: product),
                          ],
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      SDDimension.gutter,
                      0,
                      SDDimension.gutter,
                      SDSpacingConstant.h24,
                    ),
                    sliver: _ReviewList(productId: productId),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Average, stars and count, as on the product page.
class _Summary extends StatelessWidget {
  const _Summary({required this.product});

  final ProductEntity product;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return SDCard(
      padding: EdgeInsets.all(SDSpacingConstant.r16),
      child: Row(
        children: [
          Text(
            product.averageRating.toStringAsFixed(1),
            style: SDTextStyle.display(colors),
          ),
          SizedBox(width: SDSpacingConstant.w12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ReviewStars(rating: product.averageRating),
              SizedBox(height: SDSpacingConstant.h4),
              Text(
                context.loc.pdp_reviews_count(product.ratingCount),
                style: SDTextStyle.caption(colors),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewList extends StatelessWidget {
  const _ReviewList({required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductReviewsController, ProductReviewsState>(
      builder: (context, state) {
        final controller = context.read<ProductReviewsController>();
        // No reviews fills the rest of the page, centred.
        if (state.status == ProductReviewsStatus.loaded &&
            state.items.isEmpty) {
          return SDEmptyFill(
            empty: SDEmptyState(
              kind: SDEmptyKind.page,
              icon: Icons.rate_review_outlined,
              title: context.loc.pdp_reviews,
              body: state.isFiltered
                  ? context.loc.review_no_match
                  : context.loc.pdp_no_reviews,
            ),
          );
        }
        return SliverToBoxAdapter(
          child: switch (state.status) {
            ProductReviewsStatus.loading => const ListSkeleton(lines: 3),
            ProductReviewsStatus.error => SectionError(
              onRetry: () => controller.load(productId),
            ),
            ProductReviewsStatus.loaded => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < state.items.length; i++)
                  ReviewCommentItem(
                    review: state.items[i],
                    isLast: i == state.items.length - 1 && !state.hasMore,
                  ),
                if (state.isLoadingMore) const ListSkeleton(rows: 2, lines: 3),
              ],
            ),
          },
        );
      },
    );
  }
}
