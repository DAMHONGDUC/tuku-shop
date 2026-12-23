import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:system_design_media/system_design_media.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/product/domain/domain.dart';

/// Brand, rating, name and price: what you check first.
class ProductInfoSection extends StatelessWidget {
  const ProductInfoSection({super.key, required this.product});

  final ProductEntity product;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              product.brand.toUpperCase(),
              style: SDTextStyle.captionStrong(colors),
            ),
            const Spacer(),
            Icon(
              Icons.star_rounded,
              size: SDSpacingConstant.r16,
              color: colors.warning,
            ),
            SizedBox(width: SDSpacingConstant.w4),
            Text(
              '${product.averageRating.toStringAsFixed(1)} '
              '(${product.ratingCount}) · '
              '${context.loc.pdp_sold(product.purchaserCount)}',
              style: SDTextStyle.caption(colors),
            ),
          ],
        ),
        SizedBox(height: SDSpacingConstant.h8),
        Text(product.name, style: SDTextStyle.title(colors)),
        SizedBox(height: SDSpacingConstant.h8),
        Row(
          children: [
            PriceText(
              price: product.price,
              originalPrice: product.originalPrice,
              style: SDTextStyle.title(colors),
            ),
            if (product.isOnSale) ...[
              SizedBox(width: SDSpacingConstant.w8),
              TagChip(
                label: context.loc.badge_discount(product.discountPercent),
                color: colors.danger,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Shipping, delivery and returns as three small tiles.
class TrustRow extends StatelessWidget {
  const TrustRow({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        Icons.local_shipping_outlined,
        context.loc.pdp_free_shipping,
        context.loc.pdp_free_shipping_sub,
      ),
      (
        Icons.schedule_outlined,
        context.loc.pdp_delivery,
        context.loc.pdp_delivery_sub,
      ),
      (
        Icons.replay_outlined,
        context.loc.pdp_returns,
        context.loc.pdp_returns_sub,
      ),
    ];
    final colors = context.palette;

    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(width: SDSpacingConstant.w8),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(
                vertical: SDSpacingConstant.h12,
                horizontal: SDSpacingConstant.w8,
              ),
              decoration: BoxDecoration(
                color: colors.chip,
                borderRadius: BorderRadius.circular(SDSpacingConstant.r12),
                border: Border.all(color: colors.line),
              ),
              child: Column(
                children: [
                  SDIcon(items[i].$1, color: colors.primary),
                  SizedBox(height: SDSpacingConstant.h4),
                  Text(
                    items[i].$2,
                    textAlign: TextAlign.center,
                    style: SDTextStyle.captionStrong(colors)
                        .copyWith(color: colors.ink),
                  ),
                  Text(
                    items[i].$3,
                    textAlign: TextAlign.center,
                    style: SDTextStyle.note(colors),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Description, material and fit.
class DetailsSection extends StatelessWidget {
  const DetailsSection({super.key, required this.product});

  final ProductEntity product;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final label = SDTextStyle.caption(colors);
    final value = SDTextStyle.body(colors);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.loc.pdp_details, style: SDTextStyle.bodyStrong(colors)),
        SizedBox(height: SDSpacingConstant.h12),
        // Blank lines split the copy into paragraphs; a paragraph with more
        // than one line starts with its heading ("Care", "Size & fit").
        // Description photos sit between paragraphs, one after each.
        if (product.description != null)
          for (final (i, block)
              in product.description!.content.split('\n\n').indexed) ...[
            if (i > 0) SizedBox(height: SDSpacingConstant.h16),
            if (i > 0 && i - 1 < product.description!.images.length) ...[
              _DescriptionImage(
                images: product.description!.images,
                index: i - 1,
              ),
              SizedBox(height: SDSpacingConstant.h16),
            ],
            if (block.contains('\n')) ...[
              Text(
                block.substring(0, block.indexOf('\n')),
                style: SDTextStyle.bodyStrong(colors),
              ),
              SizedBox(height: SDSpacingConstant.h4),
              Text(
                block.substring(block.indexOf('\n') + 1),
                style: value.copyWith(height: 1.5),
              ),
            ] else
              Text(block, style: value.copyWith(height: 1.5)),
          ],
        SizedBox(height: SDSpacingConstant.h16),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.loc.pdp_material, style: label),
                  Text(product.material, style: value),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.loc.pdp_fit, style: label),
                  Text(product.fit, style: value),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A description photo; tap to see every description photo full screen.
class _DescriptionImage extends StatelessWidget {
  const _DescriptionImage({required this.images, required this.index});

  final List<String> images;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      button: true,
      child: GestureDetector(
        onTap: () => SDPreviewMedia(
          items: [
            for (final path in images)
              SDPreviewMediaConfig(
                filePath: path,
                isVideo: false,
                isAsset: true,
              ),
          ],
          initialIndex: index,
          closeLabel: MaterialLocalizations.of(context).closeButtonTooltip,
          playLabel: context.loc.common_play,
          pauseLabel: context.loc.common_pause,
        ).show(context),
        child: AspectRatio(
          aspectRatio: UIConstants.productImageAspect,
          child: CatalogImage(
            path: images[index],
            borderRadius: UIConstants.imageRadius,
          ),
        ),
      ),
    );
  }
}
