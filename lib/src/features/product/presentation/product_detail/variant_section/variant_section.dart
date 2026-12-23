import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/product/domain/domain.dart';

import 'variant_selection_controller.dart';

/// Color swatches and size (or phone model) chips; sold-out options stay
/// visible, struck through.
class VariantSection extends StatelessWidget {
  const VariantSection({super.key, required this.product});

  final ProductEntity product;

  static Color parseHex(String hex) =>
      Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return BlocBuilder<VariantSelectionController, VariantSelectionState>(
      builder: (context, state) {
        final controller = context.read<VariantSelectionController>();
        final stock = state.stock;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                text: '${context.loc.pdp_color} · ',
                style: SDTextStyle.body(colors).copyWith(color: colors.muted),
                children: [
                  TextSpan(
                    text: state.colorName ?? '',
                    style: SDTextStyle.bodyStrong(colors),
                  ),
                ],
              ),
            ),
            SizedBox(height: SDSpacingConstant.h8),
            Wrap(
              spacing: SDSpacingConstant.w4,
              children: [
                for (final color in product.productColors)
                  _Swatch(
                    color: parseHex(color.colorCode),
                    label: color.colorName,
                    selected: color.colorName == state.colorName,
                    onTap: () => controller.selectColor(color.colorName),
                  ),
              ],
            ),
            SizedBox(height: SDSpacingConstant.h16),
            Row(
              children: [
                Text(
                  product.secondOption == ProductOptionKind.model
                      ? context.loc.pdp_model
                      : context.loc.pdp_size,
                  style: SDTextStyle.body(colors).copyWith(color: colors.muted),
                ),
                const Spacer(),
                if (stock != null && stock > 0 && stock <= 5)
                  Text(
                    context.loc.pdp_only_left(stock),
                    style: SDTextStyle.captionStrong(colors)
                        .copyWith(color: colors.danger),
                  ),
              ],
            ),
            SizedBox(height: SDSpacingConstant.h8),
            Wrap(
              spacing: SDSpacingConstant.w8,
              runSpacing: SDSpacingConstant.h8,
              children: [
                for (final size in product.productSizes)
                  SDDimmed(
                    enabled: state.isSizeAvailable(size.name),
                    child: SDChoiceChip(
                      label: size.name,
                      selected: size.name == state.size,
                      onTap: () => controller.selectSize(size.name),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox.square(
          dimension: SDDimension.touchTarget,
          child: Center(
            child: AnimatedContainer(
              duration: UIConstants.navFast,
              width: SDSpacingConstant.w32,
              height: SDSpacingConstant.h32,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: colors.chip, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: selected ? colors.primary : colors.line,
                    spreadRadius: selected ? 2 : 1,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
