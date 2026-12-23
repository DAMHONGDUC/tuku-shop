import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/product/domain/domain.dart';

/// Sort and "On sale" as chips: one tap each, no modal.
class SortChips extends StatelessWidget {
  const SortChips({
    super.key,
    required this.sort,
    required this.onSaleOnly,
    required this.onSortChanged,
    required this.onSaleToggled,
    this.showSaleChip = true,
  });

  final ProductSort sort;
  final bool onSaleOnly;
  final ValueChanged<ProductSort> onSortChanged;
  final VoidCallback onSaleToggled;
  final bool showSaleChip;

  static String label(BuildContext context, ProductSort sort) => switch (sort) {
    ProductSort.recommended => context.loc.sort_recommended,
    ProductSort.newest => context.loc.sort_newest,
    ProductSort.priceLowToHigh => context.loc.sort_price_low,
    ProductSort.priceHighToLow => context.loc.sort_price_high,
    ProductSort.rating => context.loc.sort_rating,
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: SDDimension.touchTarget,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: SDDimension.gutter),
        children: [
          for (final option in ProductSort.values) ...[
            SDChoiceChip(
              label: label(context, option),
              selected: option == sort,
              onTap: () => onSortChanged(option),
            ),
            SizedBox(width: SDSpacingConstant.w8),
          ],
          if (showSaleChip)
            SDChoiceChip(
              label: context.loc.filter_on_sale,
              selected: onSaleOnly,
              leading: SDIcon(
                Icons.local_offer_outlined,
                size: SDIconSize.small,
              ),
              onTap: onSaleToggled,
            ),
        ],
      ),
    );
  }
}
