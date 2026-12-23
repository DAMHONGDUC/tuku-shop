import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/product/domain/domain.dart';
import 'package:tuku_shop/src/features/product/presentation/widgets/review_comment_item.dart';

import 'product_reviews_controller.dart';
import 'review_filter_chips.dart';

/// Rating summary from the product and the first few reviews; "View all"
/// opens every review on its own screen.
class ReviewsSection extends StatelessWidget {
  const ReviewsSection({super.key, required this.product});

  final ProductEntity product;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.loc.pdp_reviews, style: SDTextStyle.bodyStrong(colors)),
        SizedBox(height: SDSpacingConstant.h12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              product.averageRating.toStringAsFixed(1),
              style: SDTextStyle.title(colors),
            ),
            SizedBox(width: SDSpacingConstant.w8),
            Padding(
              padding: EdgeInsets.only(bottom: SDSpacingConstant.h4),
              child: ReviewStars(rating: product.averageRating),
            ),
            SizedBox(width: SDSpacingConstant.w8),
            Padding(
              padding: EdgeInsets.only(bottom: SDSpacingConstant.h4),
              child: Text(
                context.loc.pdp_reviews_count(product.ratingCount),
                style: SDTextStyle.caption(colors),
              ),
            ),
          ],
        ),
        SizedBox(height: SDSpacingConstant.h12),
        ReviewFilterChips(product: product),
        SizedBox(height: SDSpacingConstant.h16),
        BlocBuilder<ProductReviewsController, ProductReviewsState>(
          builder: (context, state) {
            final controller = context.read<ProductReviewsController>();
            switch (state.status) {
              case ProductReviewsStatus.loading:
                // As many rows as the preview shows.
                return const ListSkeleton(
                  rows: ProductReviewsController.previewSize,
                  lines: 3,
                );
              case ProductReviewsStatus.error:
                return SectionError(onRetry: () => controller.load(product.id));
              case ProductReviewsStatus.loaded when state.items.isEmpty:
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: SDSpacingConstant.h8),
                  child: Text(
                    context.loc.review_no_match,
                    style: SDTextStyle.body(colors)
                        .copyWith(color: colors.muted),
                  ),
                );
              case ProductReviewsStatus.loaded:
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < state.items.length; i++)
                      ReviewCommentItem(
                        review: state.items[i],
                        isLast: i == state.items.length - 1,
                      ),
                    if (state.hasMore) ...[
                      SizedBox(height: SDSpacingConstant.h12),
                      SDButton(
                        label: context.loc.pdp_view_all_reviews(
                          state.totalRecord,
                        ),
                        onPressed: () => context.push(
                          ProductRoutes.productReviewsLocation(product.id),
                        ),
                        variant: SDButtonVariant.secondary,
                      ),
                    ],
                  ],
                );
            }
          },
        ),
      ],
    );
  }
}

class ReviewStars extends StatelessWidget {
  const ReviewStars({super.key, required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star_rounded
                : rating > i - 1
                ? Icons.star_half_rounded
                : Icons.star_outline_rounded,
            size: SDSpacingConstant.r16,
            color: context.palette.warning,
          ),
      ],
    );
  }
}
