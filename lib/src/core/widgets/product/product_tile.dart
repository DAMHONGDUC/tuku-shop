import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';

/// A product card built from plain values, so any feature can show one
/// without importing the product feature. Editorial layout: the photo
/// carries the card, text sits on the page below it.
class ProductTile extends StatelessWidget {
  const ProductTile({
    super.key,
    required this.imageUrl,
    required this.name,
    required this.brand,
    required this.price,
    required this.onTap,
    this.originalPrice,
    this.rating,
    this.soldCount,
    this.badgeText,
    this.badgeColor,
    this.isFavorite,
    this.onFavoriteTap,
    this.isSoldOut = false,
  });

  final String imageUrl;
  final String name;
  final String brand;
  final double price;
  final double? originalPrice;
  final double? rating;
  final int? soldCount;
  final String? badgeText;
  final Color? badgeColor;

  /// Null hides the heart.
  final bool? isFavorite;
  final VoidCallback? onFavoriteTap;
  final VoidCallback onTap;
  final bool isSoldOut;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final meta = [
      if (rating != null && rating! > 0) '★ ${rating!.toStringAsFixed(1)}',
      if (soldCount != null && soldCount! > 0)
        context.loc.product_sold_count(AppFormat.compactCount(soldCount!)),
    ].join('  ·  ');

    return SDPressableScale(
      label: '$brand, $name',
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: UIConstants.productImageAspect,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(UIConstants.imageRadius),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: colors.chip),
                  CatalogImage(path: imageUrl),
                  if (isSoldOut) ...[
                    ColoredBox(
                      color: colors.background.withValues(alpha: 0.55),
                    ),
                    Center(
                      child: TagChip(
                        label: context.loc.pdp_sold_out,
                        color: colors.ink,
                      ),
                    ),
                  ],
                  if (badgeText != null)
                    Positioned(
                      left: SDSpacingConstant.w8,
                      top: SDSpacingConstant.h8,
                      child: TagChip(
                        label: badgeText!,
                        color: badgeColor ?? colors.danger,
                      ),
                    ),
                  if (isFavorite != null)
                    Positioned(
                      right: SDSpacingConstant.w2,
                      top: SDSpacingConstant.h2,
                      child: FavoriteButton(
                        isFavorite: isFavorite!,
                        onTap: onFavoriteTap,
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              SDSpacingConstant.w2,
              SDSpacingConstant.h8,
              SDSpacingConstant.w2,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  brand.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SDTextStyle.note(colors)
                      .copyWith(fontWeight: SDTextStyle.semibold),
                ),
                SizedBox(height: SDSpacingConstant.h2),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SDTextStyle.body(colors),
                ),
                SizedBox(height: SDSpacingConstant.h4),
                PriceText(price: price, originalPrice: originalPrice),
                SizedBox(height: SDSpacingConstant.h2),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SDTextStyle.note(colors),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TagChip extends StatelessWidget {
  const TagChip({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final foreground = color.computeLuminance() > 0.5
        ? AppColors.ink
        : AppColors.white;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: SDSpacingConstant.w6,
        vertical: SDSpacingConstant.h2,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(SDSpacingConstant.r4),
      ),
      child: Text(
        label.toUpperCase(),
        style: SDTextStyle.note(context.palette)
            .copyWith(color: foreground, fontWeight: SDTextStyle.semibold),
      ),
    );
  }
}

/// A 44 pt tap target holding a 28 pt heart disc.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.isFavorite, this.onTap});

  final bool isFavorite;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return Semantics(
      button: true,
      selected: isFavorite,
      label: context.loc.wishlist_title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox.square(
          dimension: SDDimension.touchTarget,
          child: Center(
            child: Container(
              width: SDSpacingConstant.w28,
              height: SDSpacingConstant.h30,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.92),
                shape: BoxShape.circle,
              ),
              child: AnimatedSwitcher(
                duration: UIConstants.navFast,
                transitionBuilder: (child, animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  key: ValueKey(isFavorite),
                  size: SDSpacingConstant.r16,
                  color: isFavorite ? colors.danger : AppColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ProductTileSkeleton extends StatelessWidget {
  const ProductTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: UIConstants.productImageAspect,
          child: SDSkeleton(
            radius: UIConstants.imageRadius,
            height: double.infinity,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: SDSpacingConstant.h12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SDSkeleton(height: SDSpacingConstant.h12),
              SizedBox(height: SDSpacingConstant.h8),
              SDSkeleton(height: SDSpacingConstant.h10, width: 80),
              SizedBox(height: SDSpacingConstant.h8),
              SDSkeleton(height: SDSpacingConstant.h14, width: 56),
            ],
          ),
        ),
      ],
    );
  }
}
